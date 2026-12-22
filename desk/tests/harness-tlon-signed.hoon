::  Native copies of ~nec's owner posts on ~lux's channel. The host
::  assigns .id independently of the sender's timestamp.
/-  a=tlon-activity-ver, dv=tlon-channels-ver
/+  *test, proof=tlon-channel-proof, io=harness-tlon-io
|%
++  cic  (pit:nu:cric:crypto 8 ~nec %b ~)
++  post
  |=  [id=@da at=@da story=story:v10:dv]
  ^-  [@da (may:v10:dv post:v10:dv)]
  =/  row  *post:v10:dv
  =.  row  row(id id, author ~nec, sent at, content story)
  =/  msg  (with-blob:proof [%post +.+.row] '[]')
  =/  data  (payload:proof ~nec 1 0 at [%chat ~lux %test] ~ msg)
  =/  sig  (sigh:as:cic data)
  [id %& row(blob `(append:proof '[]' at sig))]
++  sent  ~2026.12.9
++  text  `story:v10:dv`~[[%inline ~['hello']]]
++  read
  |=  [id=@da story=story:v10:dv]
  ^-  (unit [@uv @da])
  =/  b  *bowl:gall
  =.  b  b(our ~zod, now (add sent ~s1))
  =/  event=incoming-event:v8:a
    [%post [[~nec sent] id] [%chat ~lux %test] [~lux %test] story |]
  =/  attempt  |.((owner-proof:~(. io b) event))
  =/  checked
    %+  mink  [attempt %9 2 %0 1]
    |=  [ref=* raw=*]
    ^-  (unit (unit noun))
    =/  path  ;;(path raw)
    ?+  path  ~
      [%gu @ %channels *]  ``&
      [%j @ %lyfe @ %'~nec' ~]  ``(some 1)
      [%j @ %ryft @ %'~nec' ~]  ``(some 0)
      [%j @ %puby @ %'~nec' @ ~]  ``(some [1 pub:ex:cic])
        [%gx @ %channels @ %v5 %chat %'~lux' %test %posts %older *]
      ``[(gas:on-posts:v10:dv ~ ~[(post id sent text)]) ~ ~ 1 1]
    ==
  ?>  ?=(%0 -.checked)
  ;;((unit [@uv @da]) product.checked)
++  test-owner-post-binds-story-and-survives-host-id-changes
  =/  first  (read sent text)
  ?>  ?=(^ first)
  ;:  weld
      (expect-eq !>(sent) !>(+.u.first))
      (expect-eq !>(first) !>((read +(sent) text)))
      (expect-eq !>(~) !>((read sent ~[[%inline ~['different']]])))
  ==
--
