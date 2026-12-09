{
  valgrind,
  bashNonInteractive,
}:

(valgrind.override { gdb = null; }).overrideAttrs (oldAttrs: {
  strictDeps = true;

  # Shebang of vgstack
  buildInputs = oldAttrs.buildInputs ++ [ bashNonInteractive ];

  meta = oldAttrs.meta // {
    description = "${oldAttrs.meta.description} (without GDB)";
  };
})
