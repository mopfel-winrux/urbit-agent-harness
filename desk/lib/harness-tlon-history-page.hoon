::  Stateless bounded history pages. A cursor selects position, never authority.
/-  cv=tlon-chat-ver, dv=tlon-channels-ver, s=tlon-story
/+  hist=harness-tlon-history, story=harness-tlon-story,
    spec=harness-tlon-tool, reminder=harness-reminder, attachment=harness-tlon-attachment
|%
+$  message  [id=@t author=@p sent=@da text=@t clipped=?]
+$  row  [at=@da message=(unit message)]
+$  page  [messages=(list message) scanned=@ud before=(unit @da)]
++  argument
  |=  [args=json key=@t]
  ^-  @t
  ?>  ?=(%o -.args)
  =/  value  (~(get by p.args) key)
  ?~  value  ''
  ?>  ?=(%s -.u.value)
  p.u.value
++  query
  |=  args=json
  ^-  @t
  =/  text  (argument args 'query')
  ?>  &((gth (met 3 text) 0) (lte (met 3 text) 128))
  =/  blank
    %+  levy  (trip text)
    |=(char=@t |(=(char 32) =(char 10) =(char 13) =(char 9)))
  ?>  !blank
  (crip (cass (trip text)))
++  parse-time
  |=  [text=@t end-of-day=?]
  ^-  (unit @da)
  %-  mole
  |.
  =/  full=@t
    ?:  =(10 (met 3 text))
      (cat 3 text ?:(end-of-day 'T23:59:59.999999999Z' 'T00:00:00Z'))
    text
  at:(parse-rfc3339:reminder full)
::
::  Filter on sender timestamps, never on the local storage keys used by cursors.
+$  bounds  [after=(unit @da) before=(unit @da) actor=(unit @p)]
++  filters
  |=  args=json
  ^-  bounds
  =/  bound
    |=  key=@t
    ^-  (unit @da)
    ?.  (has:spec args key)  ~
    `(need (parse-time (argument args key) =('before' key)))
  =/  after  (bound 'after')
  =/  before  (bound 'before')
  ?>  |(?=(~ after) ?=(~ before) (lte u.after u.before))
  :+  after  before
  ?.  (has:spec args 'actor')  ~
  `(ship:spec (argument args 'actor'))
++  includes
  |=  [f=bounds who=@p sent=@da]
  ^-  ?
  ?&  ?~(actor.f & =(who u.actor.f))
      ?~(after.f & (gte sent u.after.f))
      ?~(before.f & (lte sent u.before.f))
  ==
++  matching-message
  |=  [f=bounds msg=(unit message)]
  ^-  (unit message)
  ?~  msg  ~
  ?.  (includes f author.u.msg sent.u.msg)  ~
  msg
++  select
  |=  [f=bounds rows=(list row)]
  ^-  (list row)
  ?:  =(*bounds f)  rows
  ::  Keep skipped keys like tombstones so even an empty page advances.
  %+  turn  rows
  |=  r=row
  r(message (matching-message f message.r))
++  cursor
  |=  [scope=@uv at=@da]
  ^-  @t
  (scot %uv (jam [%1 scope at]))
++  position
  |=  [scope=@uv token=@t]
  ^-  (unit @da)
  ?:  =('' token)  ~
  ?>  (lte (met 3 token) 256)
  =/  value  ;;([%1 scope=@uv at=@da] (cue (slav %uv token)))
  ?>  ?&  =(scope scope.value)
          (gth at.value 0)
          (lte (met 0 at.value) 128)
      ==
  `at.value
++  matches
  |=  [needle=@t message=message]
  ^-  ?
  ?:  =('' needle)  &
  ?=(^ (find (trip needle) (cass (trip text.message))))
++  scan
  |=  [rows=(list row) needle=@t]
  ^-  page
  ::  Native rows are chronological. Visit newest first; collect chronological
  ::  matches. One lookahead row makes continuation work across tombstones.
  =/  remaining  (flop rows)
  =/  limit=@ud  ?:(=('' needle) 20 64)
  =/  result=page  [~ 0 ~]
  =/  hits=@ud  0
  =/  bytes=@ud  0
  |-
  ?~  remaining  result(before ~)
  ?:  |(=(scanned.result limit) =(hits 20))  result
  =/  candidate=(unit message)
    ?~  message.i.remaining  ~
    ?.  (matches needle u.message.i.remaining)  ~
    =/  message  u.message.i.remaining
    %-  some
    %*  .  message
      text  (clip-text text.message 800)
      clipped  |(clipped.message (gth (met 3 text.message) 800))
    ==
  =/  size=@ud
    ?~  candidate  0
    (met 3 (en:json:html (message-json u.candidate)))
  ::  Preserve complete JSON under the head's 24 KB tool-result boundary.
  ::  Do not consume a matching row until it fits; the cursor must revisit it.
  ?:  (gth (add bytes size) 16.000)  result
  =.  result  result(scanned +(scanned.result), before `at.i.remaining)
  ?~  candidate  $(remaining t.remaining)
  %=  $
    remaining  t.remaining
    hits  +(hits)
    bytes  (add bytes size)
    result  result(messages [u.candidate messages.result])
  ==
++  clip-text
  |=  [text=@t cap=@ud]
  ^-  @t
  ?:  (lte (met 3 text) cap)  text
  ::  Never split a UTF-8 continuation sequence at the byte boundary. The
  ::  separate clipped flag replaces a synthetic suffix (which must not match).
  |-
  ?:  =(cap 0)  ''
  =/  next-byte=@ud  (cut 3 [cap 1] text)
  ?:  &((gte next-byte 128) (lth next-byte 192))  $(cap (dec cap))
  (end [3 cap] text)
++  make-message
  |=  [id=@t author=author:v9:dv sent=@da content=story:s]
  ^-  message
  =/  text  (story-to-text:story content)
  [id ?@(author author ship.author) sent text |]
++  make-message-blob
  |=  [id=@t author=author:v9:dv sent=@da content=story:s blob=(unit @t)]
  ^-  message
  [id ?@(author author ship.author) sent (text-with-blob:attachment content blob) |]
++  dm-post
  |=  post=writ:v7:cv
  ^-  message
  (make-message-blob (dm-id:hist id:-.post) author:+.post sent:+.post content:+.post blob:+.post)
++  dm-reply
  |=  reply=reply:v7:cv
  ^-  message
  %:  make-message-blob
    (dm-id:hist id:-.reply)
    author:+.reply
    sent:+.reply
    content:+.reply
    blob:+.reply
  ==
++  channel-post
  |=  post=post:v9:dv
  ^-  message
  %:  make-message-blob
    (scot %da id:-.post)
    author:+.+.post
    sent:+.+.post
    content:+.+.post
    blob:+.+.post
  ==
++  channel-reply
  |=  reply=reply:v10:dv
  ^-  message
  %:  make-message-blob
    (scot %da id:-.reply)
    author:+.+.reply
    sent:+.+.reply
    content:+.+.reply
    blob:+.+.reply
  ==
++  message-json
  |=  message=message
  ^-  json
  %-  pairs:enjs:format
  :~  ['message_id' %s id.message]
      ['author' %s (scot %p author.message)]
      ['sent' %s (scot %da sent.message)]
      ['text' %s (clip-text text.message 800)]
      ['text_truncated' %b |(clipped.message (gth (met 3 text.message) 800))]
  ==
++  search-note
  |=  [page=page parent=(unit message) needle=@t club=?]
  ^-  (unit @t)
  ?:  =('' needle)  ~
  =/  parent-hit=?  ?~(parent | (matches needle u.parent))
  =/  read-cmd=@t  ?:(club 'club_history' 'history')
  ?^  messages.page
    :-  ~
    %+  rap  3
    :~  'Check the hit author. Use '
        ?:(club 'club_history without query' 'history_around')
        ' for nearby messages or '  read-cmd
        ' with parent set to the root message_id for replies.'
    ==
  :-  ~
  %+  rap  3
  :~  ?:  parent-hit
        'The thread parent matched, but no replies matched on this page. '
      ?^  before.page  'No matching rows on this page. '
      'No matching rows on this page and no older rows remain. '
      ?~  before.page  ''
      'Follow next_cursor for older rows. '
      'Try '  read-cmd
      ?:  parent-hit  ' with parent and no query to read replies directly.'
      ' without query to read recent messages.'
  ==
++  encode
  |=  [scope=@uv page=page parent=(unit message) needle=@t]
  ^-  json
  (encode-with scope page parent needle |)
++  encode-club
  |=  [scope=@uv page=page parent=(unit message) needle=@t]
  ^-  json
  (encode-with scope page parent needle &)
++  encode-with
  |=  [scope=@uv page=page parent=(unit message) needle=@t club=?]
  ^-  json
  =;  result=json
    ?>  (lte (met 3 (en:json:html result)) 23.000)
    result
  =/  note=(unit @t)  (search-note page parent needle club)
  %-  pairs:enjs:format
  %+  weld
    ^-  (list [@t json])
    :~  ['messages' %a (turn messages.page message-json)]
        ['parent' ?~(parent ~ (message-json u.parent))]
        ['parent_matches' %b ?~(parent | (matches needle u.parent))]
        ['next_cursor' ?~(before.page ~ [%s (cursor scope u.before.page)])]
        ['has_more' %b ?=(^ before.page)]
        ['scanned' (numb:enjs:format scanned.page)]
        ['scan_limit' (numb:enjs:format ?:(=('' needle) 20 64))]
        ['text_limit_bytes' %n '800']
    ==
  ^-  (list [@t json])
  ?~(note ~ ~[['note' %s u.note]])
--
