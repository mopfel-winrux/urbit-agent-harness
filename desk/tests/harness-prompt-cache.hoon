/-  h=harness
/+  *test, hp=harness-provider, w=harness-provider-wire
/=  fixture  /tests/harness-provider-continuation
|%
++  native  native:fixture
++  router  router:fixture
++  cfg
  ^-  config:h
  =/  c=config:h  *config:h
  c(url native, model 'claude-sonnet-4-6', system 'Instructions.', max-context 200.000)
++  routed
  ^-  config:h
  =/  c=config:h  cfg
  c(url router, model 'anthropic/claude-sonnet-4.6')
++  history
  ^-  (list item:h)
  :~  [%user 'First?']  [%assistant 'One.' ~]  [%user 'Second?']  [%assistant 'Two.' ~]
      [%user 'Third?']
  ==
++  viewed
  |=  [=config:h items=(list item:h)]
  ^-  view:h
  =/  v=view:h  *view:h
  v(config config, items items)
++  body
  |=  [=config:h items=(list item:h)]
  ^-  json
  (payload:hp (viewed config items) %turn ~)
++  listed
  |=  [jon=json key=@t]
  ^-  (list json)
  =/  entries  (need (get:w jon key))
  ?>  ?=(%a -.entries)
  p.entries
++  marks
  |=  jon=json
  ^-  @ud
  ?+  -.jon  0
    %a  (roll (turn p.jon marks) add)
      %o
    %+  add  ?:((~(has by p.jon) 'cache_control') 1 0)
    (roll (turn ~(val by p.jon) marks) add)
  ==
::  Whether .message holds a mark in its content
::
++  marked
  |=  message=json
  ^-  ?
  =/  content  (get:w message 'content')
  ?.  ?=([~ %a *] content)  |
  (lien p.u.content |=(part=json ?=(^ (get:w part 'cache_control'))))
::  The indices of .messages that hold a mark
::
++  marked-at
  |=  messages=(list json)
  ^-  (list @ud)
  =|  at=@ud
  |-  ^-  (list @ud)
      ?~  messages  ~
      =/  rest  $(messages t.messages, at +(at))
      ?.((marked i.messages) rest [at rest])
::  The content of .message as text: a one-text-part array as its string
::
++  text-of
  |=  message=json
  ^-  @t
  =/  content  (need (get:w message 'content'))
  ?:  ?=(%s -.content)  p.content
  ?>  ?=([%a * ~] content)
  (str:w i.p.content 'text')
::  A tool round: an assistant message, with or without text, that calls a
::  tool, and the tool's result
::
++  rounds
  |=  [count=@ud text=?]
  ^-  (list item:h)
  %-  zing
  %+  turn  (gulf 1 count)
  |=  n=@ud
  =/  id  (crip "call-{(a-co:co n)}")
  :~  [%assistant ?:(text 'Checking.' '') ~[[id 'current_time' '{}']]]
      [%tool id 'current_time' '12:00 UTC']
  ==
::
++  test-only-anthropic-turns-mark-cache-boundaries
  =/  cfg=config:h  cfg
  =/  direct  (body cfg history)
  =/  chat  (body routed history)
  ;:  weld
      (expect-eq !>(4) !>((marks direct)))
      (expect-eq !>(~[1 3]) !>((marked-at (listed direct 'messages'))))
      (expect-eq !>(4) !>((marks chat)))
      (expect-eq !>(~[0 2 4]) !>((marked-at (listed chat 'messages'))))
      (expect-eq !>(0) !>((marks (body cfg(url router, model 'other') history))))
      (expect-eq !>(0) !>((marks (payload:hp (viewed cfg history) %compaction ~))))
      (expect-eq !>(0) !>((marks (payload:hp (viewed cfg history) %memory ~))))
  ==
++  test-the-system-mark-is-on-the-skills-catalog-when-there-is-one
  =/  skills  (my ~[['notes' ['Taking notes.' 'Body.']]])
  =/  catalog  (skills-catalog:hp skills)
  =/  cfg=config:h  cfg
  =/  routed=config:h  routed
  =/  v  (viewed cfg(tools ~[%skills]) history)
  =.  summary.v  `'Earlier work.'
  =/  native-body  (payload:hp v %turn skills)
  =/  chat-body  (payload:hp v(config routed(tools ~[%skills])) %turn skills)
  =/  blocks  (listed native-body 'system')
  =/  chat  (listed chat-body 'messages')
  ?>  ?=([* * * *] chat)
  ;:  weld
      (expect-eq !>(2) !>((lent blocks)))
      %+  expect-eq  !>(~[| &])
      !>((turn blocks |=(block=json ?=(^ (get:w block 'cache_control')))))
      %+  expect-eq
        !>((rap 3 ~['Instructions.' '\0a\0a' catalog '\0a\0a']))
      !>((rap 3 (turn blocks |=(block=json (str:w block 'text')))))
      (expect-eq !>(4) !>((marks native-body)))
      (expect-eq !>([%s 'Instructions.']) !>((need (get:w i.chat 'content'))))
      (expect-eq !>('user') !>((str:w i.t.chat 'role')))
      (expect-eq !>(['system' catalog]) !>([(str:w i.t.t.chat 'role') (text-of i.t.t.chat)]))
      (expect-eq !>(~[2 4 6]) !>((marked-at chat)))
  ==
++  test-marks-skip-tool-messages-calls-empty-answers-and-continuations
  =/  continued  (continued:fixture native native-body:fixture)
  =/  items=(list item:h)
    ;:  weld
        `(list item:h)`~[[%user 'Earlier?'] [%assistant 'Earlier.' ~]]
        items.continued
        ^-  (list item:h)
        :~  [%assistant 'Looking.' ~[['call_two' 'current_time' '{}']]]
            [%tool 'call_two' 'current_time' '12:01 UTC']
            [%assistant '' ~[['call_three' 'current_time' '{}']]]
            [%tool 'call_three' 'current_time' '12:02 UTC']
            [%assistant '' ~]
            [%user 'Now?']
        ==
    ==
  =/  chat  (listed (payload:hp (viewed routed items) %turn ~) 'messages')
  =/  sent  (payload:hp (viewed cfg items) %turn ~)
  =/  messages  (listed sent 'messages')
  =/  blocks=(list json)
    (zing (turn messages |=(message=json `(list json)`(listed message 'content'))))
  =/  uses=(list json)  (skim blocks |=(block=json =('tool_use' (str:w block 'type'))))
  ;:  weld
      (expect-eq !>(~[0 2 3]) !>((marked-at chat)))
      %+  expect-eq
        !>(~['Earlier.' 'Time?'])
      !>(~[(text-of (snag 2 chat)) (text-of (snag 3 chat))])
      (expect-eq !>(3) !>((lent uses)))
      (expect-eq !>(4) !>((marks sent)))
      %+  expect-eq
        !>(~['Earlier.' 'Time?'])
      !>((turn (marked-at messages) |=(at=@ud (text-of (snag at messages)))))
  ==
++  test-the-previous-boundary-is-the-previous-turns-mark-after-long-tool-runs
  %-  zing
  %+  turn  `(list [@ud ?])`~[[5 &] [5 |] [6 &] [6 |] [9 &] [9 |]]
  |=  [count=@ud text=?]
  =/  earlier=(list item:h)  ~[[%user 'Q1'] [%assistant 'A1.' ~]]
  =/  run=(list item:h)  (weld [%user 'Q2']~ (rounds count text))
  =/  during  (listed (body cfg (weld earlier run)) 'messages')
  =/  after  (body cfg ;:(weld earlier run `(list item:h)`~[[%assistant 'A2.' ~] [%user 'Q3']]))
  =/  messages  (listed after 'messages')
  =/  boundary  (marked-at during)
  ?>  ?=([@ ~] boundary)
  ;:  weld
      (expect-eq !>(~[1]) !>(boundary))
      (expect-eq !>((scag +(i.boundary) during)) !>((scag +(i.boundary) messages)))
      (expect-eq !>(4) !>((marks after)))
  ==
++  tool-round
  ^-  (list item:h)
  :~  [%user 'What time is it?']
      [%assistant 'Checking.' ~[['call_time' 'current_time' '{}']]]
      [%tool 'call_time' 'current_time' '12:00 UTC']
  ==
++  last-body
  |=  [=config:h items=(list item:h)]
  ^-  json
  (payload-with-capture:hp (viewed config items) %turn ~ ~ &)
++  without
  |=  [jon=json key=@t]
  ^-  json
  ?>  ?=(%o -.jon)
  [%o (~(del by p.jon) key)]
::  .jon with its list .key one entry shorter
::
++  shorter
  |=  [jon=json key=@t]
  ^-  json
  (put:w jon key [%a (snip (listed jon key))])
::  On chat routes, OpenRouter's included, the last step's request is the
::  request it would be with the no-tool choice added and the note after
::  everything else; the tools, the cache marks and OpenRouter's reasoning
::  details stay.
::
++  test-a-chat-request-at-the-last-step-forbids-tools-and-ends-with-the-note
  =/  cfg=config:h  cfg
  =/  reasoned  (continued:fixture router chat-body:fixture)
  %-  zing
  %+  turn
    ^-  (list [config:h (list item:h)])
    :~  [cfg(url 'https://example.test/v1/chat/completions', model 'custom-model') tool-round]
        [routed tool-round]
        [config.reasoned items.reasoned]
    ==
  |=  [=config:h tool-round=(list item:h)]
  =/  last  (last-body config tool-round)
  =/  normal  (body config tool-round)
  ;:  weld
      (expect-eq !>(`[%s 'none']) !>((get:w last 'tool_choice')))
      (expect-eq !>((get:w normal 'tools')) !>((get:w last 'tools')))
      (expect-eq !>((marks normal)) !>((marks last)))
      %+  expect-eq
        !>((pairs:enjs:format ~[['role' %s 'user'] ['content' %s last-note:hp]]))
      !>((rear (listed last 'messages')))
      (expect-eq !>(normal) !>((shorter (without last 'tool_choice') 'messages')))
  ==
::  Responses sends the no-tool choice in place of auto, and the note last,
::  after an encrypted reasoning item replayed as it was.
::
++  test-a-responses-request-at-the-last-step-forbids-tools-and-ends-with-the-note
  =/  cfg=config:h  cfg
  =/  config  cfg(url 'https://api.openai.com/v1/responses', model 'gpt-6-luna')
  =/  items=(list item:h)
    :~  [%user 'What time is it?']
        :*  %reasoning  url.config  model.config
            '[{"type":"reasoning","id":"rs","summary":[],"encrypted_content":"OPAQUE"},{"type":"function_call","call_id":"call_time","name":"current_time","arguments":"{}"}]'
        ==
        [%assistant '' ~[['call_time' 'current_time' '{}']]]
        [%tool 'call_time' 'current_time' '12:00 UTC']
    ==
  =/  last  (last-body config items)
  =/  normal  (body config items)
  ;:  weld
      %+  expect-eq  !>('OPAQUE')
      !>((str:w (snag 1 (listed last 'input')) 'encrypted_content'))
      (expect-eq !>(`[%s 'auto']) !>((get:w normal 'tool_choice')))
      (expect-eq !>(`[%s 'none']) !>((get:w last 'tool_choice')))
      (expect-eq !>((get:w normal 'tools')) !>((get:w last 'tools')))
      (expect-eq !>((responses-message:hp 'user' last-note:hp)) !>((rear (listed last 'input'))))
      %+  expect-eq  !>(normal)
      !>((shorter (put:w last 'tool_choice' [%s 'auto']) 'input'))
  ==
::  Anthropic's choice is an object. Its signed thinking is replayed as it
::  was, the marks stay where they were, and the note joins the tool result
::  in the last user message.
::
++  test-an-anthropic-request-at-the-last-step-keeps-thinking-and-ends-with-the-note
  =/  items  items:(continued:fixture native native-body:fixture)
  =/  last  (last-body cfg items)
  =/  normal  (body cfg items)
  =/  sent  (listed last 'messages')
  =/  usual  (listed normal 'messages')
  =/  final  (listed (rear sent) 'content')
  ;:  weld
      %+  expect-eq  !>(`(pairs:enjs:format ~[['type' %s 'none']]))
      !>((get:w last 'tool_choice'))
      (expect-eq !>((get:w normal 'tool_choice')) !>(`(unit json)`~))
      (expect-eq !>((get:w normal 'tools')) !>((get:w last 'tools')))
      (expect-eq !>((snip usual)) !>((snip sent)))
      (expect-eq !>((marks normal)) !>((marks last)))
      (expect-eq !>('user') !>((str:w (rear sent) 'role')))
      (expect-eq !>((listed (rear usual) 'content')) !>((snip final)))
      %+  expect-eq
        !>((pairs:enjs:format ~[['type' %s 'text'] ['text' %s last-note:hp]]))
      !>((rear final))
  ==
::  A connected runner's provider refuses any message but a tool result, so
::  its request at the last step has the no-tool choice and no note.
::
++  test-a-runner-request-at-the-last-step-has-the-choice-and-no-note
  =/  cfg=config:h  cfg
  =/  config  cfg(url 'connected://laptop')
  =/  last  (last-body config tool-round)
  ;:  weld
      (expect-eq !>(`[%s 'none']) !>((get:w last 'tool_choice')))
      (expect-eq !>((body config tool-round)) !>((without last 'tool_choice')))
  ==
--
