{ flake, inputs, lib, ... }:

(final: prev: {
  my = flake.packages."${final.stdenv.hostPlatform.system}";
  llm-agents = inputs.llm-agents.packages."${final.stdenv.hostPlatform.system}";
})
