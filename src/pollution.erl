-module(pollution).

-export([
  create_monitor/0,
  add_station/3,
  add_value/5,
  remove_value/4,
  get_one_value/4,
  get_station_min/3,
  get_daily_mean/3,
  get_measurements/1,
  get_measurements_by_type/2,
  get_mean/2,
  get_maximum_gradient_stations/3
]).

create_monitor() ->
  #{
    stations_by_name => #{},
    stations_by_coords => #{},
    measurements => []
  }.


add_station(State, Name, Coords) ->
  StationsByName = maps:get(stations_by_name, State),
  StationsByCoords = maps:get(stations_by_coords, State),

  case {maps:is_key(Name, StationsByName),
    maps:is_key(Coords, StationsByCoords)} of

    {true, _} ->
      {error, station_name_exists};

    {_, true} ->
      {error, station_coords_exists};

    {false, false} ->
      NewState = State#{
        stations_by_name => maps:put(Name, Coords, StationsByName),
        stations_by_coords => maps:put(Coords, Name, StationsByCoords)
      },
      {ok, NewState}
  end.



resolve_coords(State, {X, Y}) ->
  {ok, {X, Y}};

resolve_coords(State, Name) ->
  StationsByName = maps:get(stations_by_name, State),
  case maps:get(Name, StationsByName, undefined) of
    undefined -> {error, station_not_found};
    Coords -> {ok, Coords}
  end.

measurement_exists(Measurements, Coords, DateTime, Type) ->
  lists:any(fun(M) ->
    maps:get(coords, M) =:= Coords andalso
      maps:get(datetime, M) =:= DateTime andalso
      maps:get(type, M) =:= Type
            end, Measurements).

add_value(State, Station, DateTime, Type, Value) ->
  case resolve_coords(State, Station) of
    {error, _} = Err ->
      Err;

    {ok, Coords} ->
      Measurements = get_measurements(State),

      case measurement_exists(Measurements, Coords, DateTime, Type) of
        true ->
          {error, measurement_exists};

        false ->
          NewMeasurement = #{
            coords => Coords,
            datetime => DateTime,
            type => Type,
            value => Value
          },

          NewState = State#{
            measurements => [NewMeasurement | Measurements]
          },

          {ok, NewState}
      end
  end.


get_measurements(State) ->
  maps:get(measurements, State).

get_measurements_by_type(State, Type) ->
  [maps:get(value, M) ||
    M <- maps:get(measurements, State),
    maps:get(type, M) =:= Type].

get_mean(State, Type) ->
  Values = get_measurements_by_type(State, Type),

  case Values of
    [] ->
      {error, no_data};
    _ ->
      {ok, lists:sum(Values) / length(Values)}
  end.

remove_value(State, Station, DateTime, Type) ->
  case resolve_coords(State, Station) of
    {error, Reason} ->
      {error, Reason};

    {ok, Coords} ->
      Measurements = get_measurements(State),

      case measurement_exists(Measurements, Coords, DateTime, Type) of
        false ->
          {error, measurement_not_found};

        true ->
          NewMeasurements =
            [M || M <- Measurements,
              not (
                  maps:get(coords, M) =:= Coords andalso
                    maps:get(datetime, M) =:= DateTime andalso
                    maps:get(type, M) =:= Type
              )],

          {ok, State#{measurements => NewMeasurements}}
      end
  end.

get_one_value(State, Station, DateTime, Type) ->
  case resolve_coords(State, Station) of
    {error, _} = Err ->
      Err;

    {ok, Coords} ->
      Values =
        [maps:get(value, M) || M <- get_measurements(State),
          maps:get(coords, M) =:= Coords andalso
            maps:get(datetime, M) =:= DateTime andalso
            maps:get(type, M) =:= Type],

      case Values of
        [Value | _] ->
          {ok, Value};
        [] ->
          {error, measurement_not_found}
      end
  end.


get_station_min(State, Station, Type) ->
  case resolve_coords(State, Station) of
    {error, _} = Err ->
      Err;

    {ok, Coords} ->
      Values =
        [maps:get(value, M) || M <- get_measurements(State),
          maps:get(coords, M) =:= Coords andalso
            maps:get(type, M) =:= Type],

      case Values of
        [] ->
          {error, measurement_not_found};
        _ ->
          {ok, lists:min(Values)}
      end
  end.


get_daily_mean(State, {Date, _}, Type) ->
  Values =
    [V || M <- get_measurements(State),
      maps:get(type, M) =:= Type,
      {Date, _} = maps:get(datetime, M),
      V = maps:get(value, M)],

  case Values of
    [] ->
      {error, no_measurements_for_type};
    _ ->
      {ok, lists:sum(Values) / length(Values)}
  end.

distance({X1,Y1},{X2,Y2}) ->
  math:sqrt(math:pow(X1 - X2,2) + math:pow(Y1 - Y2,2)).

get_maximum_gradient_stations(State, {Date, _}, Type) ->
  Measurements = get_measurements(State),
  StationsByCoords = maps:get(stations_by_coords, State),

  StationValues =
    maps:to_list(
      lists:foldl(fun(M, Acc) ->
        case {maps:get(type, M), maps:get(datetime, M)} of
          {Type, {Date, _}} ->
            Coords = maps:get(coords, M),
            Value = maps:get(value, M),
            Old = maps:get(Coords, Acc, []),
            maps:put(Coords, [Value | Old], Acc);
          _ ->
            Acc
        end
                  end, #{}, Measurements)
    ),

  Stations =
    [{maps:get(Coords, StationsByCoords), Coords,
      lists:sum(Values) / length(Values)}
      || {Coords, Values} <- StationValues],

  Pairs =
    [{S1, S2} || [S1 | Rest] <- lists:tails(Stations), S2 <- Rest],

  Gradients =
    [{Name1, Name2,
      abs(V1 - V2) / distance(C1, C2)}
      || {{Name1, C1, V1}, {Name2, C2, V2}} <- Pairs,
      distance(C1, C2) =/= 0],

  case Gradients of
    [] ->
      {error, no_data};
    _ ->
      lists:max(Gradients, fun({_,_,G1}, {_,_,G2}) -> G1 =< G2 end)
  end.