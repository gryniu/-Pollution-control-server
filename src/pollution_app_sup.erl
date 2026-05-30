-module(pollution_app_sup).

-behaviour(supervisor).

-export([start_link/0]).
-export([init/1]).

start_link() ->
    supervisor:start_link({local, ?MODULE}, ?MODULE, []).

init([]) ->
    Children = [
        #{
            id => pollution_gen_server,
            start => {pollution_gen_server, start_link, []}
        }
    ],

    SupFlags = #{
        strategy => one_for_one,
        intensity => 2,
        period => 2
    },

    {ok, {SupFlags, Children}}.