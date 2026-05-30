-module(pollution_value_collector_gen_statem).

-behaviour(gen_statem).

-export([
  start_link/0,
  stop/0,
  set_station/1,
  add_value/3,
  store_data/0
]).

-export([
  init/1,
  callback_mode/0,
  waiting_for_station/3,
  collecting_values/3,
  terminate/3
]).

-define(SERVER, ?MODULE).

start_link() ->
  gen_statem:start_link({local, ?SERVER}, ?MODULE, [], []).

stop() ->
  gen_statem:stop(?SERVER).

set_station(Station) ->
  gen_statem:call(?SERVER, {set_station, Station}).

add_value(DateTime, Type, Value) ->
  gen_statem:call(?SERVER, {add_value, DateTime, Type, Value}).

store_data() ->
  gen_statem:call(?SERVER, store_data).

callback_mode() ->
  state_functions.

init([]) ->
  Data = #{
    station => undefined,
    values => []
  },
  {ok, waiting_for_station, Data}.

%% ==========================================================
%% waiting_for_station
%% ==========================================================

waiting_for_station(
    {call, From},
    {set_station, Station},
    Data
) ->
  NewData = Data#{
    station => Station,
    values => []
  },

  {next_state,
    collecting_values,
    NewData,
    [{reply, From, ok}]};

waiting_for_station(
    {call, From},
    _Request,
    Data
) ->
  {keep_state,
    Data,
    [{reply, From, {error, station_not_selected}}]}.

%% ==========================================================
%% collecting_values
%% ==========================================================

collecting_values(
    {call, From},
    {add_value, DateTime, Type, Value},
    Data
) ->
  Values = maps:get(values, Data),

  NewData = Data#{
    values => [{DateTime, Type, Value} | Values]
  },

  {keep_state,
    NewData,
    [{reply, From, ok}]};

collecting_values(
    {call, From},
    store_data,
    Data
) ->
  Station = maps:get(station, Data),
  Values = maps:get(values, Data),

  lists:foreach(
    fun({DateTime, Type, Value}) ->
      pollution_gen_server:add_value(
        Station,
        DateTime,
        Type,
        Value
      )
    end,
    Values
  ),

  CleanData = #{
    station => undefined,
    values => []
  },

  {next_state,
    waiting_for_station,
    CleanData,
    [{reply, From, ok}]};

collecting_values(
    {call, From},
    {set_station, _},
    Data
) ->
  {keep_state,
    Data,
    [{reply, From, {error, already_collecting}}]}.

terminate(_Reason, _State, _Data) ->
  ok.