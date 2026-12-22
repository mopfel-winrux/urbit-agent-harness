::  Exercise direct commands against a bound Tlon thread with a local hand.
/-  h=harness, *harness-store
/+  *test, policy=harness-defaults, hl=harness
/=  head  /app/harness
|%
++  test-model-follows-parent-until-overridden-and-default-resumes
  =/  attempt
    |.
    =/  b  *bowl:gall
    =.  b  b(our ~zod, src ~zod, now ~2026.12.9)
    =/  s  *current-state
    =.  defaults.s  builtin-config:policy
    =/  own  defaults.s(system 'Thread instructions', tools ~[%clay])
    =.  sessions.s
      %-  my
      :~  ['room' [~[[%config-replaced defaults.s(model 'parent')]] 0]]
          ['thread' [~[[%config-replaced own]] 0]]
      ==
    =.  bindings.hands.s  (my ~[['bound' ['tlon' 'address' 'thread' ~['~nec'] &]]])
    =/  loaded  (~(on-load head b) !>(s))
    =/  agent  +.loaded
    =/  commands=(list [@t @t])
      :~  ['thread' '/model']
          ['thread' '/model custom']
          ['room' '/model changed']
          ['thread' '/model']
          ['thread' '/model default']
          ['room' '/model newest']
          ['thread' '/model']
      ==
    =|  observed=(list @t)
    |-  ^-  tang
        ?~  commands
          %+  expect-eq
            !>(~['parent' 'custom' 'custom' 'custom' 'changed' 'changed' 'newest'])
          !>((flop observed))
        =/  result  (~(on-poke agent b) %harness-action !>(`action:h`[%send i.commands]))
        =/  saved  !<(current-state ~(on-save +.result b))
        =/  thread  (~(got by sessions.saved) 'thread')
        =/  cfg  config:(play:hl log.thread)
        ?>  =([system.own tools.own] [system.cfg tools.cfg])
        $(commands t.commands, agent +.result, observed [model.cfg observed])
  =/  checked
    %+  mink  [attempt %9 2 %0 1]
    |=  [ref=* raw=*]
    ^-  (unit (unit noun))
    =/  path  ;;(path raw)
    ?:  ?=([%gu @ %harness-tlon @ %$ ~] path)  ``&
    ?:  ?=([%gx @ %harness-tlon @ %main %thread %noun ~] path)  ```'room'
    ?:  (lien path |=(part=@ta =(%peer-trust part)))  ``[[& `~nec ~ %mentions ~ ~] |]
    ?:  (lien path |=(part=@ta =(%authority part)))  ``[& ~]
    ``|
  ?>  ?=(%0 -.checked)
  ;;(tang product.checked)
--
