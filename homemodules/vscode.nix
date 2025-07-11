{pkgs,...}:{
  programs.vscode.enable = true;

    home.packages = with pkgs; [
      nixd
      nixfmt-rfc-style
    ];
}