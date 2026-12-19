{ inputs }:
{
  imports = [ inputs.agent-skills.homeManagerModules.default ];

  programs.agent-skills = {
    enable = true;

    sources = {
      yomiyasu.path = inputs.yomiyasu + "/skills";
      modern-web-guidance.path = inputs.modern-web-guidance + "/skills";
    };
    skills.explicit = {
      yomiyasu.from = "yomiyasu";
      modern-web-guidance.from = "modern-web-guidance";
    };

    targets = {
      agents = {
        enable = true;
        dest = ".agents/skills";
        structure = "link";
      };
      claude = {
        enable = true;
        dest = ".claude/skills";
        structure = "link";
      };
      copilot = {
        enable = true;
        dest = ".copilot/skills";
        structure = "link";
      };
    };
  };
}
