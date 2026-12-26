# Roadmap

What Earshot is for, what comes next, and what it will not become. There are no dates here: this is
a one-person project.

## Who it is for

People whose PC has no working microphone, or only a bad one, and who have an Android phone. It
should work the first time, with no ads and no limit. It is free and open source.

## Next, in this order

1. **One permanent signature for the phone app.** Every release so far was signed with a different
   throwaway key, so an update does not install over the old app. Moving to the permanent key means
   uninstalling and reinstalling by hand once more; after that, updates install normally
2. **An easier Windows setup.** Installing the virtual cable separately is the hardest step today
3. **Encrypted audio, and one approval per new phone** ([#21](https://github.com/MrMazlum/Earshot/issues/21)).
   The phone and the PC will have to be updated together. It must not delay your voice
4. **Google Play**, once the three above are done and people outside the project have managed the
   setup without help

Still open beside that list: nobody has measured the delay from mouth to ear
([#6](https://github.com/MrMazlum/Earshot/issues/6)), and reports from
[your setup](https://github.com/MrMazlum/Earshot/issues/17) are always useful.

After that, features are added when people who use Earshot ask for them.

## Not planned

- **PC sound on the phone** ([#20](https://github.com/MrMazlum/Earshot/issues/20)). That makes it a
  headset, which is a different program with a different delay to keep down
- **An iPhone app**
- **Anything that sends audio outside your own network**, or needs an account or a server of ours

Bug fixes are always welcome, on every platform. For anything bigger, please
[open an issue](https://github.com/MrMazlum/Earshot/issues) before writing the code.
