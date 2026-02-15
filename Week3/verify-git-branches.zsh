#!/usr/bin/zsh

if [[ -n $( git status -s ) ]]
then
   print "error: you have uncommitted work"
   print "       refusing to run"
   exit
fi >&2

# This shell script should fail if any (unguarded) command fails.

set -e

TRAPEXIT ()
{
   print -l "" "check which branch you've ended up in:"
   git branch | sed 's/^/  /'
}

# Shows what we're executing, then execute it
execute ()
{
   print -- '  $' $argv
   $argv
}

execute git checkout --quiet master

execute test -f cat.txt
execute test -f dog.txt
execute test -f mouse.txt

# Checks that there are only three files

print -l * | wc -l | execute grep -q -w 3

print -l "master branch is correct" ""


execute git checkout --quiet no-dog
execute git merge-base --is-ancestor master no-dog

execute test -f cat.txt
execute test -f mouse.txt


print -l * | wc -l | execute grep -q -w 2

print -l "no-dog branch is correct" ""


execute git checkout --quiet cats
execute git merge-base --is-ancestor master cats

if execute git merge-base --is-ancestor no-dog cats
then
   print "error (no-dog should not be an ancestor of cats)!"
   false  # Force failure.
fi

beasts=( cat dog mouse lion tiger siamese )
for beast in $beasts
do
   execute test -f $beast.txt
done


print -l * | wc -l | execute grep -q -w 6

print -l "cats branch is correct" ""

execute git checkout --quiet zoo
execute git merge-base --is-ancestor cats zoo

for beast in $beasts
do
   execute test -f zoo/$beast.txt
done

# Checks that there is only one directory
print -l * | wc -l | execute grep -q -w 1
execute test -d zoo


print -l zoo/* | wc -l | execute grep -q -w 6

print -l "zoo branch is correct" ""

execute git checkout --quiet master
TRAPEXIT () {}  
