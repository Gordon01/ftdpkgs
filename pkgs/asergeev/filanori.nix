{ inputs, ... }:
{
  perSystem =
    { system, ... }:
    {
      packages.filanori = inputs.filanori.packages.${system}.filanori;
    };
}
