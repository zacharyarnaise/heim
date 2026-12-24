{
  programs.fish.functions = {
    bak = {
      description = "Create a backup of a file by appending .bak to its name. If a backup already exists, rotate the backups.";
      body = ''
        set orig $argv[1]
        set dest "$argv[1].bak"
        if test -e $dest
          mv $orig $dest.tmp
          mv $dest $orig
          mv $dest.tmp $dest
        else
          mv $orig $dest
          cp $dest $orig
          chmod ug+w $orig
        end
      '';
    };
    gts = {
      description = "Sync the current stack of numbered branches (PREFIX_1, PREFIX_2, ...) with Git Town.";
      body = ''
        set prefix (git branch --show-current | string match -rg "^(.+_)\d+\$")
        or begin
          echo "Current branch name does not end with _<number>" >&2
          return 1
        end
        git fetch origin; or return
        set parent main
        for branch in (git for-each-ref --format="%(refname)" refs/heads refs/remotes/origin | string replace -r "^refs/(heads|remotes/origin)/" "" | string match -r "^$prefix\d+\$" | sort -Vu)
          if not git show-ref --verify --quiet refs/heads/$branch
            git branch --track $branch origin/$branch; or return
          end
          git config git-town-branch.$branch.parent $parent; or return
          set parent $branch
        end
        git town sync --stack $argv
      '';
    };
    gwip = {
      description = "Commit all current changes with a WIP message.";
      body = ''
        git add -A
        git rm $(git ls-files --deleted) 2> /dev/null
        git commit --no-verify --no-gpg-sign --message "--wip--"
      '';
    };
    gwipc = {
      description = "Commit all current changes with a WIP message.";
      body = ''
        git add -A
        git rm $(git ls-files --deleted) 2> /dev/null
        git commit --no-verify --no-gpg-sign --message "--wip-- [skip ci]"
      '';
    };
  };
}
