{den, ...}: {
  den.aspects.home.git = {
    includes = [
      # `programs.git.settings.user.email` is set from `userSettings.git`,
      # gated on a different den context arg in each: `home` only exists
      # for standalone `den.homes` entries, while host-managed users
      # (`den.hosts.*.users.*`) never get one and set `userSettings`
      # directly on the user entity instead. A class module that requests
      # an entity arg that isn't in context is silently skipped, so
      # exactly one of the two ever contributes.
      den.aspects.home.git-email-fromHome
      den.aspects.home.git-email-fromUser
    ];
    homeManager = {
      pkgs,
      lib,
      ...
    }: {
      home.packages = [pkgs.git-credential-oauth];
      home.file = {
        ".config/git/codeberg".text = ''
          [user]
            email = "arichtman@noreply.codeberg.org"
        '';
        ".config/git/gitlab".text = ''
          [user]
            email = "5745803-arichtman@users.noreply.gitlab.com"
        '';
        ".config/git/github".text = ''
          [user]
            email = "10679234+arichtman@users.noreply.github.com"
        '';
        ".config/git/self-hosted-forgejo".text = ''
          [http]
            sslCert = "~/.config/git/client-cert.pem"
            sslKey = "~/.config/git/client-cert-key.pem"
          [credential]
            helper = "store"
            helper = "oauth"
        '';
      };
      programs = {
        git = let
          downloadGitignore = arguments @ {
            languages ? [],
            hash ? lib.fakeSha256,
            # Allow variadic arguments so we have one API
            ...
          }:
            builtins.fetchurl {
              url = "https://www.toptal.com/developers/gitignore/api/${lib.concatStringsSep "," arguments.languages}";
              name = "myGitignore"; # Required as both "," and "%2C" are invalid store paths
              # For some godforsaken reason arguments.hash bombs on missing property
              sha256 = hash;
            };
          sourceGitignoreList = arguments @ {
            # Default this to a no-op processing where every list item is retained.
            # TODO: Allow this to take a list of functions and recurse down to progressively apply them.
            filterFunction ? (_: true),
            ...
          }: let
            gitignoreFile = downloadGitignore arguments;
            rawText = builtins.readFile gitignoreFile;
            splitList = builtins.split "\n" rawText;
            pureList = builtins.filter (x: x != []) splitList;
          in
            builtins.filter filterFunction pureList;
        in {
          enable = true;
          ignores =
            (sourceGitignoreList {
              languages = [
                "hugo"
                "rust"
                "linux"
                "macos"
                "csharp"
                "direnv"
                "python"
                "windows"
                "terraform"
                "dotnetcore"
                "terragrunt"
                "rust-analyzer"
                "node"
                "yarn"
              ];
              hash = "12gswbdnlsx1gzqxns6s6nzsc0kkvnprr44abc1v8l6in8rjyj57";
              filterFunction = x: (x != "Cargo.lock") && !(lib.strings.hasSuffix ".tfvars" x);
            })
            ++ [".helix/" ".env"];
          attributes = import ./_attributes.nix;
          signing = {
            signByDefault = true;
            key = "~/.ssh/id_ed25519.pub";
          };
          settings = {
            includeIf = {
              # TODO: tidy
              "hasconfig:remote.*.url:git@codeberg.org:*/**" = {
                path = "~/.config/git/codeberg";
              };
              "hasconfig:remote.*.url:https://codeberg.org/**" = {
                path = "~/.config/git/codeberg";
              };
              "hasconfig:remote.*.url:git@gitlab.com:arichtman/**" = {
                path = "~/.config/git/gitlab";
              };
              "hasconfig:remote.*.url:https://gitlab.com/arichtman/**" = {
                path = "~/.config/git/gitlab";
              };
              "hasconfig:remote.*.url:git@github.com:arichtman/**" = {
                path = "~/.config/git/github";
              };
              "hasconfig:remote.*.url:https://github.com/arichtman/**" = {
                path = "~/.config/git/github";
              };
              "hasconfig:remote.*.url:https://forgejo.services.richtman.au/**" = {
                path = "~/.config/git/self-hosted-forgejo";
              };
            };
            user = {
              name = "Ariel Richtman";
              # Apparently stops leakage of system-derived "email" address
              # Ref: https://github.com/anydigital/git-private-emails/blob/a030c5742e75fc46358dfc9344db0be847c37968/.gitconfig#L16-L17
              useConfigOnly = true;
            };
            alias = {
              c = "commit";
              co = "checkout";
              s = "status";
              b = "branch";
              S = "switch";
              d = "diff";
              f = "fetch";
              bl = "blame";
              xclean = "clean --force -x --exclude '.env'";
            };
            gpg.format = "ssh";
            maintenance = {
              auto = "false";
              strategy = "incremental";
            };
            # ref: https://andrewlock.net/working-with-stacked-branches-in-git-is-easier-with-update-refs/
            rebase = {
              updateRefs = true;
              autoStash = true;
              autoSquash = true;
            };
            fetch = {
              prune = true;
              pruneTags = true;
              all = true;
            };
            merge.autoStash = true;
            init.defaultBranch = "main";
            pull = {
              rebase = true;
            };
            # Disallow insecure protocols
            protocol = {
              http.allow = "never";
              git.allow = "never";
            };
            credential.helper = "store";
            push = {
              autoSetupRemote = true;
              default = "current";
              followTags = true;
            };
            url =
              {
                "https://github.com" = {
                  insteadOf = "gh";
                };
                "https://gitlab.com" = {
                  insteadOf = "gl";
                };
                "https://codeberg.org" = {
                  insteadOf = "cb";
                };
                # TODO: revisit with Oauth and self-hosted Forgejo.
                #   Not sure forcing SSH protocol use makes sense
                # Ref: https://is-a.cat/@ar/114307233150170664
                "git@codeberg.org:" = {
                  insteadOf = "https://codeberg.org/";
                };
                "git@gitlab.com:" = {
                  insteadOf = "https://gitlab.com/";
                };
              }
              # TODO: This is obviously a hack for work.
              #   Either do it properly or fix the root issue
              // lib.optionalAttrs (!pkgs.stdenv.hostPlatform.isAarch) {
                "git@github.com:" = {
                  insteadOf = "https://github.com/";
                };
              };
            # Ref: https://blog.gitbutler.com/how-git-core-devs-configure-git/
            branch.sort = "-committerdate";
            tag.sort = "version:refname";
            help.autocorrect = "prompt";
            commit.verbose = true;
            rerere = {
              enabled = true;
              autoUpdate = true;
            };
          };
        };
      };
    };
  };

  # TODO: git config user block is placed after remote-conditional includeIf
  #   which causes user.email to be overriden back to default.
  den.aspects.home.git-email-fromHome = {
    homeManager = {home, ...}: {
      programs.git.settings.user.email = home.userSettings.git.email;
    };
  };

  den.aspects.home.git-email-fromUser = {
    homeManager = {
      user,
      lib,
      ...
    }:
      lib.mkIf (user ? userSettings) {
        programs.git.settings.user.email = user.userSettings.git.email;
      };
  };
}
