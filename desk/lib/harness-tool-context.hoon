::  Keep the journal, recall, and checkpoint inputs lossless. Only project
::  the copy of a tool result sent back to the model on a turn.
/-  h=harness
/+  hl=harness, ht=harness-tools, text=harness-text, ctx=harness-context, runner=harness-runner
|%
++  preview-size  12.000
::  +transient: large web observations age out. Other MCP
::  results, such as receipts for actions, keep their previews.
::
++  transient
  |=  name=@t
  ^-  ?
  |(=('http_fetch' name) =('web_search' name))
::  +stale: protect the active exchange and latest completed one, including
::  inputs received mid-turn. Walk oldest first in complete batches so a
::  small addition leaves the cached prefix alone. Count savings against
::  previews, not raw results.
::
++  stale
  |=  [items=(list item:h) positions=(list @ud)]
  ^-  (set @ud)
  =/  cuts  (flop (boundaries:ctx items))
  ?.  ?=([@ @ *] cuts)  ~
  =.  items  (scag i.t.cuts items)
  =|  selected=(set @ud)
  =|  pending=(list @ud)
  =|  savings=@ud
  |-
  ?~  items  selected
  ?~  positions  selected
  =/  it  i.items
  =/  at  i.positions
  ?.  ?=(%tool -.it)  $(items t.items, positions t.positions)
  =/  bytes  (min preview-size (met 3 body.it))
  ?.  ?&  (gte bytes 2.048)
          !(is-error:hl body.it)
          (transient name.it)
      ==
    $(items t.items, positions t.positions)
  =.  pending  [at pending]
  =.  savings  (add savings (sub bytes 128))
  ?:  (lth savings 32.768)  $(items t.items, positions t.positions)
  %=  $
    items  t.items
    positions  t.positions
    selected  (~(gas in selected) pending)
    pending  ~
    savings  0
  ==
::
++  can-project
  |=  =view:h
  ^-  ?
  ::  Connected agents require the exact prefix.
  ?^  (route:runner url.config.view)  |
  (tool-granted:ht 'lcm_read' tools.config.view)
++  marker
  |=  at=@ud
  %+  rap  3
  :~  '\0a[Shortened tool result. Use lcm_read eventCount="'
      (scot %ud at)  '" for the original and follow nextOffset.]'
  ==
++  project
  |=  =view:h
  ^-  (list item:h)
  ?.  (can-project view)  items.view
  =/  items  items.view
  =/  positions  positions.view
  =/  omit  (stale items positions)
  |-  ^-  (list item:h)
      ?~  items  ~
      ?~  positions  items
      =/  it  i.items
      =/  at  i.positions
      :-  ?.  ?=(%tool -.it)  it
          ::  Never truncate a recovery page or a skill's instructions.
          ?:  |(=('lcm_read' name.it) =('read_skill' name.it))  it
          =/  old  (~(has in omit) at)
          ?.  |(old (gth (met 3 body.it) 16.384))  it
          =/  prefix  ?:(old '' (clip-plain:text body.it preview-size))
          it(body (cat 3 prefix (marker at)))
      $(items t.items, positions t.positions)
--
