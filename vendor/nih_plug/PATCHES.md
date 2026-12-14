# Local nih-plug copy

Source: https://github.com/robbert-vdh/nih-plug, commit `de421011f41a6d10fc8c7a6084e4f4dee0143683`
(`nih_plug` and `nih_plug_derive` only; licensed under ISC, see `LICENSE`).
The workspace section was removed from `Cargo.toml`. All other changes are marked with
`STEREO-DELAY PATCH` in the source:

- `src/wrapper/clap/wrapper.rs`: after the host loads plugin state, request
  `clap_host_params.rescan(CLAP_PARAM_RESCAN_VALUES)`. Without it Studio One restores the state
  but keeps displaying default parameter values (for example `0.0 ms`).
- `src/wrapper/vst3/wrapper.rs`: after `IComponent::setState()`, send
  `restartComponent(kParamValuesChanged)` for the same reason.
- Both wrappers mark `BoolParam` and `EnumParam` parameters as lists (`CLAP_PARAM_IS_ENUM`,
  VST3 `kIsList`) so generic host editors can show a switch or menu instead of a knob.
