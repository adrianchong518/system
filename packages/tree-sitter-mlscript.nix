{ fetchFromGitHub, tree-sitter, ... }:

tree-sitter.buildGrammar {
  language = "mlscript";
  version = "0.1.0";

  src = fetchFromGitHub {
    owner = "Derppening";
    repo = "tree-sitter-mlscript";
    rev = "12295b39cb851b6dbcbabed7dd20e2fa45ee08ff";
    hash = "sha256-QnvQK4rPVrjtxk4GbHHZ4ySecbkho7Yt/WSZ8UBpJLg=";
  };
}
