-module(pollution_gen_server).
-behaviour(gen_server).

-export([
  start_link/0,
  add_station/2,
  add_value/4,
  remove_value/3,
  get_one_value/3,
  get_station_min/2,
  get_daily_mean/2,
  get_measurements/0,
  get_measurements_by_type/1,
  get_mean/1,
  get_maximum_gradient_stations/2
]).
-export([
  init/1,
  handle_call/3,
  handle_cast/2,
  handle_info/2,
  terminate/2,
  code_change/3,
  crash/0
]).

-define(SERVER, ?MODULE).

-spec(start_link() ->
  {ok, pid()} | ignore | {error, term()}).
start_link() ->
  gen_server:start_link({local, ?SERVER}, ?MODULE, [], []).

%%%===================================================================
%%% gen_server callbacks
%%%===================================================================

init([]) ->
  {ok, pollution:create_monitor()}.

handle_call({add_station, Name, Coords}, _From, State) ->
  case pollution:add_station(State, Name, Coords) of
    {ok, NewState} ->
      {reply, ok, NewState};
    {error, Reason} ->
      {reply, {error, Reason}, State}
  end;

handle_call({add_value, Station, DateTime, Type, Value}, _From, State) ->
  case pollution:add_value(State, Station, DateTime, Type, Value) of
    {ok, NewState} ->
      {reply, ok, NewState};
    {error, Reason} ->
      {reply, {error, Reason}, State}
  end;

handle_call({remove_value, Station, DateTime, Type}, _From, State) ->
  case pollution:remove_value(State,Station, DateTime, Type) of
    {ok, NewState} ->
      {reply, ok, NewState};
    {error, Reason} ->
      {reply, {error, Reason}, State}
  end;

handle_call({get_one_value, Station, DateTime, Type}, _From, State) ->
  case pollution:get_one_value(State,Station, DateTime, Type) of
    {ok, Value} ->
      {reply, Value, State};
    _ ->
      {reply, error, State}
  end;

handle_call({get_station_min, Station, Type}, _From, State) ->
  case pollution:get_station_min(State,Station, Type) of
    {ok, Value} ->
      {reply, Value, State};
    _ ->
      {reply, error, State}
  end;

handle_call({get_daily_mean, DateTime, Type}, _From, State) ->
  {reply, pollution:get_daily_mean(State, DateTime, Type), State};

handle_call({get_measurements}, _From, State) ->
  {reply, pollution:get_measurements(State), State};

handle_call({get_measurements_by_type, Type}, _From, State) ->
  {reply, pollution:get_measurements_by_type(State, Type), State};

handle_call({get_mean, Type}, _From, State) ->
  case pollution:get_mean(State, Type) of
    {ok, Value} -> {reply, Value, State};
    {error, Reason} -> {reply, {error, Reason}, State}
  end;

handle_call({get_maximum_gradient_stations, DateTime, Type}, _From, State) ->
  {reply, pollution:get_maximum_gradient_stations(State, DateTime, Type), State};

handle_call(crash, _From, State) ->
  1/0.


handle_cast(_Request, State) ->
  {noreply, State}.

handle_info(_Info, State) ->
  {noreply, State}.

terminate(_Reason, _State) ->
  ok.

code_change(_OldVsn, State, _Extra) ->
  {ok, State}.

crash() ->
  gen_server:call(?SERVER, crash).


%% API
add_station(Name, Coords) ->
  gen_server:call(
    ?SERVER,
    {add_station, Name, Coords}
  ).

add_value(Station, DateTime, Type, Value) ->
  gen_server:call(
    ?SERVER,
    {add_value, Station, DateTime, Type, Value}
  ).

remove_value(Station, DateTime, Type) ->
  gen_server:call(
    ?SERVER,
    {remove_value, Station, DateTime, Type}
  ).

get_one_value(Station, DateTime, Type) ->
  gen_server:call(
    ?SERVER,
    {get_one_value, Station, DateTime, Type}
  ).

get_station_min(Station, Type) ->
  gen_server:call(
    ?SERVER,
    {get_station_min, Station, Type}
  ).

get_daily_mean(DateTime, Type) ->
  gen_server:call(
    ?SERVER,
    {get_daily_mean, DateTime, Type}
  ).

get_measurements() ->
  gen_server:call(
    ?SERVER,
    {get_measurements}
  ).

get_measurements_by_type(Type) ->
  gen_server:call(
    ?SERVER,
    {get_measurements_by_type, Type}
  ).

get_mean(Type) ->
  gen_server:call(
    ?SERVER,
    {get_mean, Type}
  ).

get_maximum_gradient_stations(DateTime, Type) ->
  gen_server:call(
    ?SERVER,
    {get_maximum_gradient_stations, DateTime, Type}
  ).
