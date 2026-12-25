--[[ NerveDeck for Lightroom Classic: lets the NerveDeck app's dial and keys drive Lightroom through
the Lightroom Classic SDK. See README.md in https://github.com/NerveDeck/nervedeck-lightroom-companion. ]]

return {
  LrSdkVersion = 13.0,
  LrSdkMinimumVersion = 10.0, -- Lightroom Classic 10 (color grading); LrSelection needs 6.0
  LrToolkitIdentifier = 'com.nervedeck.lightroom',
  LrPluginName = 'NerveDeck',
  LrPluginInfoUrl = 'https://github.com/NerveDeck/nervedeck-lightroom-companion',
  LrPluginInfoProvider = 'PluginInfo.lua',
  LrInitPlugin = 'Init.lua',
  LrForceInitPlugin = true, -- start listening when Lightroom starts, not when a menu is first used
  LrShutdownPlugin = 'Shutdown.lua',
  LrDisablePlugin = 'Shutdown.lua',
  LrEnablePlugin = 'Init.lua',
  VERSION = { major = 1, minor = 0, revision = 1, build = 0 },
}
