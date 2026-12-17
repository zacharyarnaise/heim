{pkgs, ...}: {
  imports = [
    ./nixvim

    ./ansible.nix
    ./direnv.nix
    ./gh.nix
    ./git.nix
    ./golang.nix
    ./gpg.nix
    ./k3d.nix
    ./k8s.nix
    ./lua.nix
    ./nix.nix
    ./podman.nix
    ./python.nix
    ./ssh.nix
    ./tilt.nix
    ./vscode.nix
  ];

  home.packages = builtins.attrValues {
    inherit
      (pkgs)
      age
      hugo
      nmap
      nodejs
      openssl
      pnpm
      postgresql_18
      sops
      ;
  };
}
