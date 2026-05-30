-module(polluton_genserver).
-behaviour(gen_server).

-export([start_link/0]).


-export([init/1, handle_call/3, handle_cast/2, handle_info/2, terminate/2,
  code_change/3]).

-define(SERVER, ?MODULE).

-record(polluton_genserver_state, {}).


-spec(start_link() ->
  {ok, Pid :: pid()} | ignore | {error, Reason :: term()}).
start_link() ->
  gen_server:start_link({local, ?SERVER}, ?MODULE, [], []).

%%%===================================================================
%%% gen_server callbacks
%%%===================================================================

%% @private
%% @doc Initializes the server
-spec(init(Args :: term()) ->
  {ok, State :: #polluton_genserver_state{}} | {ok, State :: #polluton_genserver_state{}, timeout() | hibernate} |
  {stop, Reason :: term()} | ignore).
init([]) ->
  {ok, pollution:create_monitor()}.

%% @private
%% @doc Handling call messages
-spec(handle_call(Request :: term(), From :: {pid(), Tag :: term()},
    State :: #polluton_genserver_state{}) ->
  {reply, Reply :: term(), NewState :: #polluton_genserver_state{}} |
  {reply, Reply :: term(), NewState :: #polluton_genserver_state{}, timeout() | hibernate} |
  {noreply, NewState :: #polluton_genserver_state{}} |
  {noreply, NewState :: #polluton_genserver_state{}, timeout() | hibernate} |
  {stop, Reason :: term(), Reply :: term(), NewState :: #polluton_genserver_state{}} |
  {stop, Reason :: term(), NewState :: #polluton_genserver_state{}}).
handle_call(Request, _From, State) ->
  {reply, ok, State}.

%% @private
%% @doc Handling cast messages
-spec(handle_cast(Request :: term(), State :: #polluton_genserver_state{}) ->
  {noreply, NewState :: #polluton_genserver_state{}} |
  {noreply, NewState :: #polluton_genserver_state{}, timeout() | hibernate} |
  {stop, Reason :: term(), NewState :: #polluton_genserver_state{}}).
handle_cast(_Request, State = #polluton_genserver_state{}) ->
  {noreply, State}.

%% @private
%% @doc Handling all non call/cast messages
-spec(handle_info(Info :: timeout() | term(), State :: #polluton_genserver_state{}) ->
  {noreply, NewState :: #polluton_genserver_state{}} |
  {noreply, NewState :: #polluton_genserver_state{}, timeout() | hibernate} |
  {stop, Reason :: term(), NewState :: #polluton_genserver_state{}}).
handle_info(_Info, State = #polluton_genserver_state{}) ->
  {noreply, State}.

%% @private
%% @doc This function is called by a gen_server when it is about to
%% terminate. It should be the opposite of Module:init/1 and do any
%% necessary cleaning up. When it returns, the gen_server terminates
%% with Reason. The return value is ignored.
-spec(terminate(Reason :: (normal | shutdown | {shutdown, term()} | term()),
    State :: #polluton_genserver_state{}) -> term()).
terminate(_Reason, _State = #polluton_genserver_state{}) ->
  ok.

%% @private
%% @doc Convert process state when code is changed
-spec(code_change(OldVsn :: term() | {down, term()}, State :: #polluton_genserver_state{},
    Extra :: term()) ->
  {ok, NewState :: #polluton_genserver_state{}} | {error, Reason :: term()}).
code_change(_OldVsn, State = #polluton_genserver_state{}, _Extra) ->
  {ok, State}.

%%%===================================================================
%%% Internal functions
%%%===================================================================
