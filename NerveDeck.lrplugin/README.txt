NerveDeck for Lightroom Classic
==============================

Lets the NerveDeck app (https://github.com/NerveDeck/nervedeck) control Lightroom Classic 10 or newer
through the Lightroom Classic SDK: Develop sliders on its dial with live values, modules, photos,
flags, ratings, colour labels, rotate, copy / paste settings, auto tone, before / after and undo.

Install
-------
Easiest: run the setup of the "Lightroom Classic" plugin in NerveDeck. It copies this folder into
Lightroom's Modules folder, where Lightroom loads it at start-up:
  Windows: %APPDATA%\Adobe\Lightroom\Modules
  macOS:   ~/Library/Application Support/Adobe/Lightroom/Modules

Or by hand: put this folder somewhere it can stay and add it with File > Plug-in Manager > Add.

Restart Lightroom. When NerveDeck first links, Lightroom asks you to allow it; click Allow.

Link
----
The plug-in listens on this computer only (localhost), on two ports: 58770 for NerveDeck's commands
and 58771 for answers and changes (an LrSocket either sends or receives). Change them in
File > Plug-in Manager > NerveDeck (then Reload Plug-in) and in NerveDeck's setup, if another app
uses them. Only the NerveDeck you allowed can drive Lightroom; "Forget NerveDeck" there undoes it.

Source, privacy and help: https://github.com/NerveDeck/nervedeck-lightroom-companion
