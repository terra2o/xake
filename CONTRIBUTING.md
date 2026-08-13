# Contributing

We are using Godot 4.7.

New weapon or enemy = new `.tres` in `resources/weapons/` or `resources/enemies/`. Don't add code for it. (weapon and enemies are examples, we can have new "anything" that is doom-y)

Scripts (`gun.gd`, `enemy.gd`) stay generic and just read from a Resource (`WeaponData`, `EnemyData`). No enums, no match statements on ids.

Reusable behavior (like `health.gd`) goes in its own component script, not copy pasted into player.gd / enemy.gd.

Small PRs please.

## Using LLMs in the project

Please say so if you did. Keep in mind I don't think it's such a good thing, since it's impossible for me to know how good of a dev you are. It's too powerful of a tool for anyone to have.
If you did use LLMs, make sure you at least understand what it did, reviewed it, checked for anything that's bad practice.
Don't do "big things" with LLMs, it's just bad to do so and could cause licensing issues.

## Using genAI for assets (art, music, sfx...)

Everything about genAI is forbidden. Don't contribute to this project if you use genAI.
