# Privacy

The NerveDeck plug-in for Lightroom Classic:

- **collects nothing and sends nothing to the internet.** It has no analytics, no telemetry and no
  crash reporting. It opens two ports on `localhost` only (58770 and 58771 unless you change
  them), which programs on other computers can't reach.
- **answers only the NerveDeck you allowed**: the first message on every connection must carry the
  pairing token you allowed in Lightroom's dialog; anything else is refused.
- **tells NerveDeck only what its keys show**: the current module, the selected photo's file name,
  flag, rating and colour label, and the values of the Develop settings. That goes no further than
  NerveDeck on the same computer. Photos, previews, metadata and the catalog stay in Lightroom.
- **stores only** the allowed pairing token and the two port numbers, in this plug-in's Lightroom
  preferences. **File ▸ Plug-in Manager ▸ NerveDeck ▸ Forget NerveDeck** removes the token.

For NerveDeck itself see the [NerveDeck privacy policy](https://github.com/NerveDeck/nervedeck/blob/master/app/src/legal/privacy.md).
Questions: open an issue at https://github.com/NerveDeck/nervedeck-lightroom-companion/issues.
