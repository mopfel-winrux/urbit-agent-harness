/-  t=harness-tlon, h=harness, cr=harness-cron, hh=harness-hand
/+  *test, c=harness-tlon-continuity
|%
++  test-thread-parent-requires-the-same-actor-and-destination
  =/  saved=state-3:t  *state-3:t
  =/  dm  dm
  =/  room=$>(%channel destination:t)  [%channel [%chat ~nec %test] ~]
  =.  identities.saved
    (my ~[[[~bud to.dm] 'dm'] [[~bud room] 'room']])
  =.  lanes.saved
    %-  my
    :~  ['main' dm]
        ['thread' dm(to [%dm ~bud `[~bud ~2026.9.9]])]
        ['post' dm(to room(parent `~2026.9.9))]
        ['other' dm(actor ~nec, to room(parent `~2026.9.9))]
    ==
  ;:  weld
      (expect-eq !>(`'dm') !>((main:c 'thread' saved)))
      (expect-eq !>(`'room') !>((main:c 'post' saved)))
      (expect-eq !>(~) !>((main:c 'other' saved)))
      (expect-eq !>(~) !>((main:c 'main' saved)))
      (expect-eq !>(~) !>((main:c 'missing' saved)))
  ==
++  test-proof-time-window
  =/  now  ~2026.9.10..10.00.00
  =/  oldest  (sub now ~m10)
  =/  newest  (add now ~m1)
  =/  ok
    |=  [cutoff=@da at=@da]
    ?=(^ (accept-proof:c now cutoff ~ 0v1 at))
  ;:  weld
      (expect-eq !>(&) !>((ok ~2026.9.9 oldest)))
      (expect-eq !>(|) !>((ok ~2026.9.9 (dec oldest))))
      (expect-eq !>(&) !>((ok ~2026.9.9 newest)))
      (expect-eq !>(|) !>((ok ~2026.9.9 +(newest))))
      (expect-eq !>(|) !>((ok now now)))
  ==
::
++  test-receipt-limit-keeps-live-proofs-until-expiry
  =/  now  ~2026.9.10
  =/  full=(map @uv @da)
    %+  roll  (gulf 1 4.096)
    |=  [n=@ saved=(map @uv @da)]
    (~(put by saved) n ?:(=(1 n) now (add now ~m1)))
  =/  next  (need (accept-proof:c +(now) ~2026.9.9 full 0v0 now))
  ;:  weld
      (expect-eq !>(~) !>((accept-proof:c now ~2026.9.9 full 0v0 now)))
      (expect-eq !>(4.096) !>(~(wyt by next)))
      (expect-eq !>(|) !>((~(has by next) 0v1)))
      (expect-eq !>(&) !>((~(has by next) 0v0)))
      (expect-eq !>(~) !>((accept-proof:c +(now) ~2026.9.9 full 0v2 now)))
  ==
::
++  test-detached-route-keeps-receipts-and-starts-a-fresh-conversation
  =/  saved=state-3:t  *state-3:t
  =.  saved
    %=  saved  epoch  7  lanes  (my ~[['s' dm] ['other' dm]])  routes
        (my ~[['s' ['binding' %ready]] ['other' ['other-binding' %ready]]])  identities
        (my ~[[[~bud [%dm ~bud ~]] 's']])  deliveries  (my ~[[0v1 [1 %send %uncertain 'external']]])
    ==
  =.  jobs.saved  (my ~[[0v1 [[~bud 'event' [%dm ~bud ~] 'Hello'] 's' %observe '']]])
  =/  db=state:hh  *state:hh
  =.  bindings.db
    %-  my
    :~  ['binding' ['tlon' 'dm/~bud' 's' ~['~bud'] |]]
        ['other-binding' ['tlon' 'dm/~bud' 'other' ~['~bud'] &]]
    ==
  =/  next  (detach-routes:c saved db)
  ;:  weld
      (expect-eq !>(8) !>(epoch.next))
      (expect !>(!=('s' (~(got by identities.next) [~bud [%dm ~bud ~]]))))
      (expect-eq !>(1) !>(~(wyt by identities.next)))
      (expect-eq !>(deliveries.saved) !>(deliveries.next))
      (expect-eq !>(~) !>(jobs.next))
      (expect-eq !>((my ~[['other' dm]])) !>(lanes.next))
      (expect !>(!(~(has by routes.next) 's')))
      (expect-eq !>(next) !>((detach-routes:c next db)))
      (expect !>(!=((binding:c 's' 7) (binding:c 's' epoch.next))))
  ==
++  policy
  ^-  policy:t
  [& `~lux (my ~[[~bud ~[%web]]]) %mentions ~ ~]
++  dm
  ^-  lane:t
  [~bud [%dm ~bud ~] 7 ~[%web]]
++  test-unrelated-grant-change-preserves-conversation
  =/  policy  policy
  =/  next  policy(trusted (~(put by trusted.policy) ~zod ~[%skills]))
  (expect !>(!(affected:c policy next dm)))
++  test-grant-order-is-not-a-revocation
  =/  policy  policy
  =/  before  policy(trusted (my ~[[~bud ~[%web %skills]]]))
  =/  after  policy(trusted (my ~[[~bud ~[%skills %web %web]]]))
  (expect !>(!(affected:c before after dm)))
++  test-actor-grant-change-retires-its-authorization
  =/  policy  policy
  =/  next  policy(trusted (my ~[[~bud ~[%skills]]]))
  (expect !>((affected:c policy next dm)))
++  test-removal-and-regrant-are-not-the-same-authority
  =/  policy  policy
  =/  revoked  policy(trusted ~)
  (expect !>(&((affected:c policy revoked dm) (affected:c revoked policy dm))))
++  test-owner-handoff-preserves-unrelated-trusted-actor
  =/  policy  policy
  (expect !>(!(affected:c policy policy(owner `~nec) dm)))
++  test-promotion-changes-authority-even-with-same-tools
  =/  policy  policy
  (expect !>((affected:c policy policy(owner `~bud) dm)))
++  test-mentions-change-affects-channels-not-dms
  =/  policy  policy
  =/  dm  dm
  =/  next  policy(response %all)
  =/  channel  dm(to [%channel [%chat ~nec %test] ~])
  (expect !>(&(!(affected:c policy next dm) (affected:c policy next channel))))
++  test-disable-and-enable-fence-all-actors
  =/  policy  policy
  =/  disabled  policy(enabled |)
  (expect !>(&((affected:c policy disabled dm) (affected:c disabled policy dm))))
++  test-binding-generation-is-separate-from-identity
  =/  dm  dm
  =/  sid  (identity:c ~bud to.dm)
  (expect !>(&(!=((binding:c sid 7) (binding:c sid 8)) =(sid (identity:c ~bud to.dm)))))
++  test-unrelated-edit-keeps-existing-admission-cutoff
  =/  policy  policy
  =/  new  policy(trusted (~(put by trusted.policy) ~zod ~[%skills]))
  =/  cuts  (cutoffs:c policy new ~ (my ~[[~bud ~2026.9.5]]) ~2026.9.6)
  (expect !>(&(=(~2026.9.5 (~(got by cuts) ~bud)) =(~2026.9.6 (~(got by cuts) ~zod)))))
++  test-cutoff-tombstones-are-bounded
  =/  cuts  (cutoffs:c policy policy ~ (my ~[[~nec ~2026.9.5]]) ~2026.9.6)
  (expect !>(!(~(has by cuts) ~nec)))
++  test-identities-separate-actors-and-exact-threads
  =/  dm  dm
  =/  sid  (identity:c ~bud to.dm)
  %-  expect
  !>(&(!=(sid (identity:c ~lux to.dm)) !=(sid (identity:c ~bud [%dm ~bud `[~bud ~2026.9.6]]))))
--
