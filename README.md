# Video App Clone: a SwiftUI architecture study

The same SwiftUI video app built **six times**, once per architecture pattern, so you can compare MVC, MVVM, MVP, Clean Architecture, VIPER and Redux on identical features. Every pattern has its own branch, every step is its own commit, and every branch has unit tests.

> This is a learning project. All videos, channels and users are mock JSON data. It is not affiliated with any real video platform.

## Requirements

- Xcode 27.3 or later
- iOS 27.0 deployment target (run it on the iPhone 17 simulator or a device)
- No packages or API keys: everything runs on bundled mock data

## How to study this repo

```bash
git clone https://github.com/stoskar/YouTubeClone-SwiftUI.git
cd YouTubeClone-SwiftUI
git switch pattern/mvvm          # pick any branch below
open Youtube_clone.xcodeproj
```

Then **⌘R** to run the app and **⌘U** to run its tests.

`main` holds only the empty Xcode project and this README. All the code lives on the branches.

## Branch map

```
main (empty project + README)
└── feature/phase-0-foundation      splash, tab bar, shared components
    └── feature/shorts-screen
        └── feature/subscriptions-screen
            └── feature/library-screen
                └── feature/account-screen      ← plain SwiftUI UI, no architecture yet
                    ├── pattern/mvc
                    ├── pattern/mvvm
                    │   └── feature/search-screen
                    │       └── feature/channel-page
                    ├── pattern/mvp
                    ├── pattern/clean-architecture
                    ├── pattern/viper
                    └── pattern/redux
```

1. **`feature/*` up to `account-screen`**: the UI built screen by screen with hardcoded content. Start here if you're new to SwiftUI layout.
2. **`pattern/*`**: six branches, all started from `feature/account-screen`, each turning the same UI into a real app with one architecture.
3. **`feature/search-screen` → `feature/channel-page`**: new features added on top of MVVM, showing how the chosen pattern grows.

## What every pattern implements

The same slice, so differences come only from the architecture:

- All four tabs (Home, Shorts, Subscriptions, Library) loading mock JSON
- Account screen and account switcher
- Video detail with a working Subscribe button
- Home category filter chips
- Tapping a short on Home opens it first in the Shorts tab (a rule that crosses screens)
- Unit tests with Swift Testing

## The six patterns

| Branch | Pattern | Where the logic lives | Look at | Tests |
|---|---|---|---|---|
| `pattern/mvc` | MVC | `@Observable` Controllers that read JSON themselves | `Controllers/` | 31 |
| `pattern/mvvm` | MVVM | ViewModels; data through service protocols injected in `init` | `ViewModels/`, `Services/` | 33 |
| `pattern/mvp` | MVP | Plain Presenters that call `display…` on a passive view | `Presenters/`, `Views/*/…ViewState.swift` | 27 |
| `pattern/clean-architecture` | Clean Architecture | Use cases and entities in a Domain layer; Data layer behind repositories | `Domain/`, `Data/`, `Presentation/`, `App/` | 35 |
| `pattern/viper` | VIPER | Interactor (data) + Presenter (display) + Router (navigation) per module | `Modules/<Screen>/` | 26 |
| `pattern/redux` | Redux | Pure reducers over one `AppState`; effects for async work | `Redux/`, `Redux/Features/` | 38 |

**Size of each branch** (Swift lines in the app, tests excluded; the starting UI is 1,228 lines):

| Pattern | Swift files | Lines | Added to starting UI |
|---|---|---|---|
| MVC | 29 | 1,981 | +753 |
| MVVM | 34 | 2,168 | +940 |
| Redux | 40 | 2,468 | +1,240 |
| MVP | 40 | 2,543 | +1,315 |
| Clean Architecture | 53 | 2,695 | +1,467 |
| VIPER | 58 | 3,133 | +1,905 |

### Suggested study order

1. **MVC**: the smallest step from plain views. Notice why its tests have to read the real JSON.
2. **MVVM**: the same code with services injected. Compare its tests with MVC's.
3. **MVP**: see what "the view is passive" costs in SwiftUI (the `ViewState` adapter).
4. **Clean Architecture**: rules like "liking a short clears a dislike" become pure, fake-free code.
5. **VIPER**: every piece behind a protocol; count the files one feature touches.
6. **Redux**: one source of truth; see how the Home-short-to-Shorts rule becomes three lines in `appReducer`.

### Useful git commands for comparing

```bash
# Every step of one pattern, oldest first
git log --oneline --reverse feature/account-screen..pattern/mvvm

# The same screen in two patterns
git diff pattern/mvc pattern/mvvm -- Youtube_clone/Views/Home/HomeView.swift

# Everything a pattern added to the plain UI
git diff --stat feature/account-screen pattern/redux
```

## Which pattern to pick

| Situation | Pick |
|---|---|
| Prototype, or a screen with no logic | MVC or plain views |
| Most SwiftUI apps, solo or a small team | **MVVM** |
| Growing domain rules, or a real API coming | Clean Architecture |
| Many screens sharing state, or complex navigation | Redux |
| Large team splitting a UIKit-style app by screen | VIPER |
| Learning what "passive view" means | MVP |

The project continues on **MVVM**, which fits SwiftUI best for an app this size.

## Built on MVVM after the comparison

**`feature/search-screen`**
- Search opened from the top bar on three tabs
- Filtering by title or channel, ignoring case and accents
- 300 ms debounce with `.task(id:)` and `Task.sleep` (no Combine)
- Recent searches: search key, tap to reuse, fill, swipe to delete
- Recent searches saved with `UserDefaults` behind a `RecentSearchStore` protocol
- Tapping a result opens video detail

**`feature/channel-page`**
- Channel page: avatar, handle, video count, Subscribe and the channel's videos
- One ViewModel using two services, each failing in its own way
- `ChannelAvatarView` extracted and opened from Subscriptions and from video detail

`feature/channel-page` has 70 passing tests.

## Testing

Every branch has a `Youtube_cloneTests` target using Swift Testing (`@Test`, `#expect`, parameterized `arguments:`). How a test is written shows each pattern's trade-off:

| Pattern | What a test needs |
|---|---|
| MVC | Nothing can be faked: tests read the real JSON |
| MVVM | One fake service per ViewModel |
| MVP | Fake services and a spy view that records `display…` calls |
| Clean | No fakes for domain rules; fake repositories for use cases |
| VIPER | A fake or spy for every protocol (output, interactor, router) |
| Redux | Plain function calls on reducers; a fake environment for effects |

## Not built yet (ideas to try yourself)

- The centre **＋** button
- Subscription state shared between screens (each MVVM screen keeps its own copy today)
- Real video playback (video detail shows a placeholder player)
- Loading shimmer and a mini player
- A real API service instead of mock JSON: with MVVM it's one new `VideoService`
