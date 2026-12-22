/-  *harness-store, h=harness
/+  *test, storage=harness-store, policy=harness-defaults
|%
++  test-model-selection-survives-the-store-upgrade
  =/  old  *state-0:storage
  =/  cfg  builtin-config:policy
  =.  defaults.old  cfg
  =.  sessions.old
    %-  my
    :~  ['owner' [~[[%config-replaced cfg]] 1]]
        ['thread' [~[[%config-replaced cfg(model 'chosen')]] 2]]
    ==
  =/  saved  (load:storage !>(old))
  ;:  weld
      (expect-eq !>(sessions.old) !>(sessions.saved))
      (expect-eq !>((silt ~['thread'])) !>(model-overrides.saved))
      (expect-eq !>(saved) !>((load:storage !>(saved))))
  ==
++  test-model-capacity-cache-migration-preserves-all-saved-fields
  =/  old=state-c0  *state-c0
  =/  config  builtin-config:policy
  =.  config  config(max-context 123.456, zdr &, fallbacks ~[['openrouter' 'backup']])
  =.  old
    %=  old
      defaults  config
      sessions  %-  my
                :~  :*  'retained'
                        [~[[%input-admitted [%user 'Keep my work']] [%config-replaced config]] 7]
                    ==
                ==
      provider-keys  (my ~[['openrouter' 'fixture-key']])
      js-timeouts  (my ~[['retained' ~s45]])
    ==
  =/  migrated  (envelope:storage !>(old))
  ;:  weld
      (expect-eq !>(+.old) !>(+.+>.migrated))
      (expect-eq !>(~) !>(model-contexts.migrated))
      (expect-eq !>(migrated) !>((envelope:storage !>(migrated))))
  ==
--
