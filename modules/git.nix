{ ... }:

{
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "Vladimir Markov";
        email = "49807858+withoutboat@users.noreply.github.com";
      };
      init.defaultBranch = "main";
    };
  };
}
