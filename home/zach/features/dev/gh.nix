{
  home.persistence."/persist".files = [
    ".config/gh/hosts.yml"
  ];

  programs.gh = {
    enable = true;

    settings = {
      editor = "nvim";
      git_protocol = "ssh";
      prefer_editor_prompt = "enabled";
    };
  };
}
