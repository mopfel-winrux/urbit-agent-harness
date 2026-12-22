::  Versioned, bounded native reads for one already-authorized destination.
/-  t=harness-tlon, cv=tlon-chat-ver, dv=tlon-channels-ver
/+  hp=harness-tlon-history-page, hist=harness-tlon-history,
    paths=harness-tlon-paths
|_  bowl=bowl:gall
+*  read-path  ~(. paths [our now]:bowl)
++  load
  |=  [to=destination:t before=(unit @da) count=@ud]
  ^-  [parent=(unit message:hp) rows=(list row:hp)]
  ?>  &((gth count 0) (lte count 65))
  =/  window=path
    ?~  before  /newest/(scot %ud count)
    /older/(scot %ud u.before)/(scot %ud count)
  ?-  -.to
      %dm
    ?^  parent.to
      =/  post=(may:v7:cv writ:v7:cv)
        .^  (may:v7:cv writ:v7:cv)  %gx
          (dm-post:read-path who.to u.parent.to)
        ==
      ?>  ?=(%& -.post)
      =/  rows
        ?~  before  (top:dm-replies:hist replies:+.post count)
        (bat:dm-replies:hist replies:+.post before count)
      :-  `(dm-post:hp +.post)
      %+  turn  rows
      |=  [at=@da value=(may:v7:cv reply:v7:cv)]
      ^-  row:hp
      [at ?:(?=(%| -.value) ~ `(dm-reply:hp +.value))]
    =/  target=path
      %+  weld
        (dm-writs:read-path who.to)
      (weld window /light/chat-paged-writs-4)
    =/  page=paged-writs:v7:cv  .^(paged-writs:v7:cv %gx target)
    :-  ~
    %+  turn  (tap:on:writs:v7:cv writs.page)
    |=  [at=@da value=(may:v7:cv writ:v7:cv)]
    ^-  row:hp
    [at ?:(?=(%| -.value) ~ `(dm-post:hp +.value))]
      %channel
    ?^  parent.to
      ::  A thread reads at %v5, the first version whose replies carry
      ::  their blob, its parent with them.
      =/  page=paged-posts:v10:dv
        .^  paged-posts:v10:dv  %gx
          %+  weld  (channel-posts:read-path %v5 nest.to)
          /older/(scot %ud +(u.parent.to))/1/outline/channel-posts-5
        ==
      ::  The exclusive upper bound selects the parent at its exact post ID.
      =/  parent  (get:on-posts:v10:dv posts.page u.parent.to)
      ?>  ?=([~ %& *] parent)
      =/  post  +.u.parent
      =/  target=path
        %+  weld
          (channel-replies:read-path %v5 nest.to u.parent.to)
        (weld window /channel-replies-5)
      =/  =replies:v10:dv  .^(replies:v10:dv %gx target)
      :-  %-  some
          %:  make-message-blob:hp
            (scot %da id:-.post)
            author:+.+.post
            sent:+.+.post
            content:+.+.post
            blob:+.+.post
          ==
      %+  turn  (tap:on-replies:v10:dv replies)
      |=  [at=@da value=(may:v10:dv reply:v10:dv)]
      ^-  row:hp
      [at ?:(?=(%| -.value) ~ `(channel-reply:hp +.value))]
    =/  target=path
      %+  weld
        (channel-posts:read-path %v4 nest.to)
      (weld window /outline/channel-posts-4)
    =/  page=paged-posts:v9:dv  .^(paged-posts:v9:dv %gx target)
    :-  ~
    %+  turn  (tap:on-posts:v9:dv posts.page)
    |=  [at=@da value=(may:v9:dv post:v9:dv)]
    ^-  row:hp
    [at ?:(?=(%| -.value) ~ `(channel-post:hp +.value))]
  ==
--
