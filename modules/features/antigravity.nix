{
  flake.modules.homeManager.antigravity = {
    # Apply the bro skill's style from the first reply.
    home.file.".gemini/config/rules/bro.md".text = ''
      ---
      trigger: always_on
      ---

      Speak plainly, like one human talking to another. Keep replies short
      and clear. Avoid jargon. When a technical term matters, explain it
      in everyday words.
    '';
  };
}
