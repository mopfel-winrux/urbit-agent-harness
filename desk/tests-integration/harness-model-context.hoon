::  Catalog metadata updates capacity without admitting or retrying model work.
/-  ac=acp, h=harness, *harness-store, renew=harness-oauth
/+  *test, policy=harness-defaults, hl=harness, auth=harness-auth, mc=harness-model-context
/=  head  /app/harness
|%
++  isolated
  |=  attempt=$-(* tang)
  =/  result  (mink [attempt %9 2 %0 1] |=([* *] ``%.n))
  ?>  ?=(%0 -.result)
  ;;(tang product.result)
++  bowl
  ^-  bowl:gall
  =/  value  *bowl:gall
  value(our ~zod, src ~zod, now ~2026.10.2)
++  fixture
  ^-  current-state
  =/  saved  *current-state
  =/  cfg  builtin-config:policy
  =.  cfg  cfg(url device-url:auth, model 'gpt-6-luna', max-context 80.000)
  =/  failed=(list event:h)
    :~  [%llm-failed 0 'context budget exhausted']
        [%llm-requested 0 %turn]
        [%input-admitted [%user 'Keep the current request']]
        [%config-replaced cfg]
    ==
  =/  waiting=(list event:h)
    :~  [%llm-routed 0 cfg]
        [%llm-requested 0 %turn]
        [%input-admitted [%user 'Wait for my response']]
        [%config-replaced cfg]
    ==
  %=  saved
    defaults  cfg(model 'gpt-6-astra', max-context 272.000)
    peer-base  `cfg
    summary-models  [`cfg `cfg]
    local-mcp-seen  1
    provider-keys  (my ~[['openai-device' 'fixture-token'] ['openai-account' 'fixture-account']])
    sessions
      %-  my
      :~  ['failed' [failed 1]]
          ['pending' [waiting 1]]
          ['unknown' [~[[%config-replaced cfg(model 'unknown', max-context 123.456)]] 0]]
          ['custom' [~[[%config-replaced cfg(url 'https://example.test/responses')]] 0]]
      ==
  ==
++  requests
  |=  cards=(list card:agent:gall)
  ^-  (list http-card:renew)
  %+  murn
    cards
  |=  c=card:agent:gall
  ^-((unit http-card:renew) ?:(?=([%pass [%model-context *] %arvo %i %request *] c) `c ~))
++  release-request
  |=  cards=(list card:agent:gall)
  ^-  http-card:renew
  =/  found
    %+  murn  cards
    |=  c=card:agent:gall
    ^-  (unit http-card:renew)
    ?:(?=([%pass [%codex-release *] %arvo %i %request *] c) `c ~)
  ?>  ?=([* ~] found)
  i.found
++  reply
  |=  raw=@t
  ^-  client-response:iris
  [%finished [200 ~] `['application/json' (as-octs:mimes:html raw)]]
++  catalog
  %-  reply
  '{"models":[{"slug":"gpt-6-luna","context_window":272000,"max_context_window":872000},{"slug":"gpt-6-astra","context_window":272000,"max_context_window":872000}]}'
++  test-reload-refreshes-every-known-route-without-retrying-work
  %-  isolated
  |=  ignored=*
  =/  loaded  (~(on-load head bowl) !>(fixture))
  =/  initial  !<(current-state ~(on-save +.loaded bowl))
  =/  lookup  (release-request -.loaded)
  =/  fetched
    %+  ~(on-arvo +.loaded bowl)
      wire.lookup
    [%iris %http-response (reply '{"version":"1.2.3"}')]
  =/  sent  (requests -.fetched)
  =/  request  (snag 0 sent)
  =/  updated  (~(on-arvo +.fetched bowl) wire.request [%iris %http-response catalog])
  =/  saved  !<(current-state ~(on-save +.updated bowl))
  =/  again  (~(on-arvo +.updated bowl) wire.request [%iris %http-response catalog])
  =/  repeated  !<(current-state ~(on-save +.again bowl))
  =/  failed  (play:hl log:(~(got by sessions.saved) 'failed'))
  =/  pending  (play:hl log:(~(got by sessions.saved) 'pending'))
  ?>  ?&  ?=(^ peer-base.saved)
          ?=(^ compaction.summary-models.saved)
          ?=(^ lcm.summary-models.saved)
          ?=(^ route.pending)
      ==
  ;:  weld
      (expect-eq !>(1) !>((lent sent)))
      (expect-eq !>(%'GET') !>(method.request.request))
      (expect-eq !>(codex-release-url:auth) !>(url.request.lookup))
      (expect-eq !>(~) !>(header-list.request.lookup))
      (expect-eq !>(~) !>((requests -.loaded)))
      (expect-eq !>((cat 3 catalog-prefix:auth '1.2.3')) !>(url.request.request))
      %-  expect
      !>  %+  lien  header-list.request.request
          |=([k=@t v=@t] =([k v] ['authorization' 'Bearer fixture-token']))
      %-  expect
      !>  %+  lien
            header-list.request.request
          |=([name=@t value=@t] &(=('chatgpt-account-id' name) =(value 'fixture-account')))
      (expect-eq !>(872.000) !>(max-context.defaults.saved))
      (expect-eq !>(872.000) !>(max-context.u.peer-base.saved))
      (expect-eq !>(872.000) !>(max-context.u.compaction.summary-models.saved))
      (expect-eq !>(872.000) !>(max-context.u.lcm.summary-models.saved))
      (expect-eq !>(872.000) !>(max-context.config.failed))
      (expect-eq !>(`'context budget exhausted') !>(err.failed))
      (expect-eq !>(~[[%user 'Keep the current request']]) !>(items.failed))
      (expect-eq !>(`[0 %turn]) !>(pending.pending))
      (expect-eq !>(80.000) !>(max-context.config.u.route.pending))
      %+  expect-eq
        !>((~(got by sessions.initial) 'unknown'))
      !>((~(got by sessions.saved) 'unknown'))
      %+  expect-eq
        !>((~(got by sessions.initial) 'custom'))
      !>((~(got by sessions.saved) 'custom'))
      (expect-eq !>(saved) !>(repeated))
      %-  expect
      !>(!(lien -.updated |=(c=card:agent:gall ?=([%pass * %arvo %i %request *] c))))
  ==
++  test-unavailable-or-invalid-metadata-preserves-saved-capacity
  %-  isolated
  |=  ignored=*
  =/  loaded  (~(on-load head bowl) !>(fixture))
  =/  initial  !<(current-state ~(on-save +.loaded bowl))
  =/  lookup  (release-request -.loaded)
  =/  fetched  (~(on-arvo +.loaded bowl) wire.lookup [%iris %http-response (reply '{}')])
  =/  request  (snag 0 (requests -.fetched))
  %-  zing
  %+  turn
    ^-  (list client-response:iris)
    :~  [%finished [401 ~] ~]  (reply 'invalid JSON')
        (reply '{"models":[{"slug":"gpt-6-luna","max_context_window":0}]}')
    ==
  |=  response=client-response:iris
  =/  updated  (~(on-arvo +.fetched bowl) wire.request [%iris %http-response response])
  (expect-eq !>(initial) !>(!<(current-state ~(on-save +.updated bowl))))
++  test-credential-identity-fences-late-catalog-responses
  %-  isolated
  |=  ignored=*
  =/  loaded  (~(on-load head bowl) !>(fixture))
  =/  lookup  (release-request -.loaded)
  =/  fetched  (~(on-arvo +.loaded bowl) wire.lookup [%iris %http-response (reply '{}')])
  =/  request  (snag 0 (requests -.fetched))
  =/  initial  !<(current-state ~(on-save +.loaded bowl))
  =.  provider-keys.initial
    %+  ~(put by provider-keys.initial)
      'openai-device'
    'replacement-token'
  =/  reloaded  (~(on-load +.loaded bowl) !>(initial))
  =/  current  !<(current-state ~(on-save +.reloaded bowl))
  =/  updated
    %+  ~(on-arvo +.reloaded bowl)
      wire.request
    [%iris %http-response catalog]
  (expect-eq !>(current) !>(!<(current-state ~(on-save +.updated bowl))))
++  test-concurrent-context-refreshes-share-a-lookup-and-ignore-a-stale-wake
  %-  isolated
  |=  ignored=*
  =/  loaded  (~(on-load head bowl) !>(fixture))
  =/  initial  (release-request -.loaded)
  =/  first  (~(on-arvo +.loaded bowl) wire.initial [%iris %http-response (reply '{}')])
  =/  later  bowl
  =.  now.later  (add now.later ~h6)
  =/  one  '{"jsonrpc":"2.0","id":1,"method":"session/new"}'
  =/  two  '{"jsonrpc":"2.0","id":2,"method":"session/new"}'
  =/  =update:v1:ac  [%messages 'fixture' %agent ~[[1 now.later one] [2 now.later two]]]
  =/  batch  (~(on-agent +.first later) /acp/watch [%fact %acp-update-1 !>(update)])
  =/  lookup  (release-request -.batch)
  =/  timers
    (skim -.batch |=(c=card:agent:gall ?=([%pass [%codex-release *] %arvo %b %wait *] c)))
  =/  fetched
    %+  ~(on-arvo +.batch later)  wire.lookup
    [%iris %http-response (reply '{"version":"2.3.4"}')]
  =.  now.later  (add now.later ~s3)
  =/  stale  (~(on-arvo +.fetched later) wire.lookup [%behn %wake ~])
  ;:  weld
      (expect-eq !>(1) !>((lent timers)))
      (expect-eq !>(1) !>((lent (requests -.fetched))))
      (expect-eq !>(~) !>((requests -.stale)))
  ==
++  test-release-timeout-dispatches-only-once
  %-  isolated
  |=  ignored=*
  =/  loaded  (~(on-load head bowl) !>(fixture))
  =/  lookup  (release-request -.loaded)
  =/  at=@da  (add now:bowl ~s3)
  =/  later  bowl
  =.  now.later  at
  =/  wake  (~(on-arvo +.loaded later) wire.lookup [%behn %wake ~])
  =/  sent  (requests -.wake)
  ?>  ?=([* ~] sent)
  =/  late
    %+  ~(on-arvo +.wake later)
      wire.lookup
    [%iris %http-response (reply '{"version":"1.2.3"}')]
  =/  cancel=card:agent:gall  [%pass wire.lookup %arvo %i %cancel-request ~]
  ;:  weld
      (expect !>((lien -.wake |=(c=card:agent:gall =(c cancel)))))
      (expect-eq !>(device-models:auth) !>(url.request.i.sent))
      (expect-eq !>(~) !>((requests -.late)))
  ==
++  picker
  |=  [id=@ud url=@t]
  ^-  sign:agent:gall
  =/  frame
    %+  rap  3
    :~
      '{"jsonrpc":"2.0","id":1,"method":"harness/provider/models","params":{"provider":"openai","url":'
      (en:json:html s+url)  '}}'
    ==
  =/  =update:v1:ac  [%messages 'picker' %agent ~[[id now:bowl frame]]]
  [%fact %acp-update-1 !>(update)]
++  picked
  |=  cards=(list card:agent:gall)
  ^-  http-card:renew
  =/  found
    %+  murn  cards
    |=  c=card:agent:gall
    ^-  (unit http-card:renew)
    ?:(?=([%pass [%models *] %arvo %i %request *] c) `c ~)
  ?>  ?=([* ~] found)
  i.found
++  test-picker-caches-release-and-retries-a-rejected-version-once
  %-  isolated
  |=  ignored=*
  =/  loaded  (~(on-load head bowl) !>(fixture))
  =/  ask  (~(on-agent +.loaded bowl) /acp/watch (picker 1 catalog-url:auth))
  =/  lookup  (release-request -.ask)
  =/  fetched
    %+  ~(on-arvo +.ask bowl)
      wire.lookup
    [%iris %http-response (reply '{"version":"1.2.3"}')]
  =/  sent  (picked -.fetched)
  =/  again  (~(on-agent +.fetched bowl) /acp/watch (picker 2 catalog-url:auth))
  =/  cached  (picked -.again)
  =/  reject=sign-arvo  [%iris %http-response %finished [426 ~] ~]
  =/  retry  (~(on-arvo +.again bowl) wire.sent reject)
  =/  fallback  (picked -.retry)
  =/  failed  (~(on-arvo +.retry bowl) wire.fallback reject)
  =/  after  (~(on-agent +.failed bowl) /acp/watch (picker 3 catalog-url:auth))
  =/  reused  (picked -.after)
  ;:  weld
      (expect-eq !>(~) !>(header-list.request.lookup))
      (expect-eq !>((cat 3 catalog-prefix:auth '1.2.3')) !>(url.request.sent))
      (expect-eq !>(url.request.sent) !>(url.request.cached))
      (expect-eq !>(device-models:auth) !>(url.request.fallback))
      (expect-eq !>(device-models:auth) !>(url.request.reused))
      (expect !>(!(lien -.failed |=(c=card:agent:gall ?=([%pass * %arvo %i %request *] c)))))
  ==
++  test-picker-refuses-a-different-providers-catalog
  %-  isolated
  |=  ignored=*
  =/  loaded  (~(on-load head bowl) !>(fixture))
  =/  asked  (~(on-agent +.loaded bowl) /acp/watch (picker 1 xai-models:auth))
  =/  saved  !<(current-state ~(on-save +.asked bowl))
  ;:  weld
      (expect-eq !>(~) !>(model-requests.saved))
      (expect !>(!(lien -.asked |=(c=card:agent:gall ?=([%pass * %arvo %i %request *] c)))))
  ==
--
