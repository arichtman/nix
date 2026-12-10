# defines all hosts + users + homes.
# then config their aspects in as many files you want
{den, ...}: {
  # define an standalone home-manager for ublueOS machines
  den.homes = rec {
    x86_64-linux = {
      "arichtman@bluefin" = {
        # Module arguments go here
        userSettings = {
          git.email = "git@richtman.au";
          homeManager.stateVersion = "22.11";
        };
      };
      # TODO: This merge reference is bit clunky but unsure how to reference quoted key directly
      "arichtman@bruce-banner" =
        x86_64-linux.${"arichtman@bluefin"};
    };
  };

  den.hosts.aarch64-darwin.AU-AM-1820 = {
    includes = [
      den.aspects.darwin
    ];
    users.arichtman = {
      # This shouldn't be necessary but here we are
      classes = ["homeManager"];
      userSettings = {
        git.email = "Ariel.Richtman@SilverRailTech.com";
        homeManager.stateVersion = "22.11";
      };
    };
  };
}
