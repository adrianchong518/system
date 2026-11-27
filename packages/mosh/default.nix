{ mosh, ... }:
mosh.overrideAttrs (old: {
  patches = old.patches or [ ] ++ [ ./cursor.patch ];
})
