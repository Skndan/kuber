# Changelog

## 2.1.1 (2027-01-01)

### Bug fixes

- **android:** add ProGuard rule to suppress missing Guava j2objc annotation warning ([ced95b1](https://github.com/Skndan/kuber/commit/ced95b1c74b573b286430482a9d3e7e0e6fb963f))

## 2.1.0 (2027-01-01)

### Features

- **analytics:** integrate Mixpanel and Firebase Analytics with consent support ([1f02a96](https://github.com/Skndan/kuber/commit/1f02a968d22cf6c7b27b67f49125e243e06a3b7c))
- **security:** require biometric authentication to enable app lock and add app version display ([4a014ec](https://github.com/Skndan/kuber/commit/4a014ecdae01717ef18c40a401745edc00044b2d))
- **widget:** add home-screen widget for quick cash expense logging ([3f08944](https://github.com/Skndan/kuber/commit/3f08944483d6f5f997dc199fa410d74f6199a9f4))
- **subscription:** integrate RevenueCat for Kuber Pro purchases and restore ([a368cb2](https://github.com/Skndan/kuber/commit/a368cb25d4f21e2822b9327a750a4d6c8569e135))
- **category:** add emoji picker widget with search and budgeting suggestions ([38ad1e8](https://github.com/Skndan/kuber/commit/38ad1e8961484386291b7925411808171b22c37b))
- **onboarding:** ask what name to use during first open ([2bbe6b7](https://github.com/Skndan/kuber/commit/2bbe6b76ada8fc487fd29495431f8c5fdd138f8a))
- **onboarding:** choose a daily, weekly, monthly or yearly budget ([1a8b190](https://github.com/Skndan/kuber/commit/1a8b190ccc42e21e08aa816ef78f635fb74414a2))
- use income and expense instead of credit and debit ([8446853](https://github.com/Skndan/kuber/commit/8446853f90b95db85bcad700ff80cfe56ea8e9be))
- add charts view, income category filtering, and home dashboard insights ([56fd0db](https://github.com/Skndan/kuber/commit/56fd0db72eebc402a90dd06e943971d9d2c59869))
- integrate custom numeric keypad across onboarding, accounts, and budget forms ([3bdd024](https://github.com/Skndan/kuber/commit/3bdd024e4649b975f91d238e269927c3aa78eca1))
- implement K-35 transaction types and K-13 onboarding flow ([0b68c6a](https://github.com/Skndan/kuber/commit/0b68c6a99320b61a4117be3a50d8e126eada0e3a))

### Bug fixes

- **home:** switch only between budgets that exist ([c1c86e0](https://github.com/Skndan/kuber/commit/c1c86e0fe607f207d3c244888f240208fd4060e6))
- **budget:** move the dates when the period changes ([ce42fb8](https://github.com/Skndan/kuber/commit/ce42fb8607dc27ef8a58112220ded720c7e120ca))
- **home:** count an overpaid card as money held ([5024ffd](https://github.com/Skndan/kuber/commit/5024ffd04795ec252e5add8c8ad9e1f12fc59690))
- **transaction:** update income or expense when the category changes ([26e7fd9](https://github.com/Skndan/kuber/commit/26e7fd9cea3b896fc95255dd9d33b36ce2dc7999))
- **onboarding:** take the first expense off the account balance ([ff38fb8](https://github.com/Skndan/kuber/commit/ff38fb8b51dc333abe71bd0fda470b67f7831118))

### Other changes

- **profile:** rebrand developer info, update links, and hide subscription and analytics options ([a61cff6](https://github.com/Skndan/kuber/commit/a61cff63cd323661fa3650624781940f5973fbe7))
- **home:** temporarily comment out MonthPoster widget in home view ([4384984](https://github.com/Skndan/kuber/commit/438498486d105db3f8c9a18e66647625f5fea3cb))
- remove charts action button from root view app bar ([215f706](https://github.com/Skndan/kuber/commit/215f706ec344b9d2864aa124dab0d24f48531273))
- **onboarding:** enhance onboarding finalization with confetti celebration, daily average preview, and improved notification consent ([622f6e5](https://github.com/Skndan/kuber/commit/622f6e54355ba7eea504293b5c73916ddefcad8d))
- **onboarding:** overhaul accounts, budget, and expense steps with improved drafts and UI ([3cceda7](https://github.com/Skndan/kuber/commit/3cceda756bc91ab2a8ad1f17dbf1f1839b1bf681))
- **onboarding:** revamp plan step with interactive insights and falling chip animations ([70d4751](https://github.com/Skndan/kuber/commit/70d4751e79db7a94e1089c0a8b893d569b905b99))
- **onboarding:** overhaul onboarding flow with interactive month stories, dynamic cost steps, and updated UI widgets ([9884805](https://github.com/Skndan/kuber/commit/9884805dd4e89e9d5e95a990dbed29056a5b8fde))
- **onboarding:** update onboarding UI layout, splash screen design, and question steps ([078da6b](https://github.com/Skndan/kuber/commit/078da6b9a3e1221e4398dcd84d7fd93bd84d0c99))
- remove CoinFall animation component and associated usages ([0ed5499](https://github.com/Skndan/kuber/commit/0ed5499bca4c9329be378cb39f8911c3b0fe1a27))
- update backlog with K-31 to K-54 tasks and roadmap revisions ([290edf7](https://github.com/Skndan/kuber/commit/290edf7043fc9f1cdb5fadce87cc368fb8e44e1f))

## 2.0.0 (2026-12-31)

### Breaking changes

- **database:** replace Isar with Drift (data stored by earlier builds is not imported) ([2d9fb07](https://github.com/Skndan/kuber/commit/2d9fb070ef980398a1e13e142048a58c337e60a8))

### Features

- **budget:** add configurable month cycle start day for monthly budgets ([4194ac7](https://github.com/Skndan/kuber/commit/4194ac717bfc1a139d0ad3dd6c367fa147541f9a))
- **transaction:** delete transactions and change their category ([084aa7e](https://github.com/Skndan/kuber/commit/084aa7ea7c4617fd4237c3a8573cf50de3634c6a))
- **transaction:** add deleting transactions ([0eb6b77](https://github.com/Skndan/kuber/commit/0eb6b77cf9828d7bdefc6a0e22b92607568aacb3))
- **database:** support joinable write transactions ([6ada3a4](https://github.com/Skndan/kuber/commit/6ada3a4baf174597b99bcda3ba272c44af324a28))
- add dev notification probe for payment analysis and update CI/env configs ([1af4ae0](https://github.com/Skndan/kuber/commit/1af4ae028cead0971ff7966ec1f71a3cd736222a))

### Bug fixes

- **budget:** correct today's spend and daily average calculations in summary ([b227cae](https://github.com/Skndan/kuber/commit/b227caea3f6f4f60cc7f20ea12f9da11741ff60a))
- **category:** correct balances when a category type changes ([82916c5](https://github.com/Skndan/kuber/commit/82916c505c1987b937cac2dbbfa4cbb619d5b7ec))
- **budget:** calculate spending from transactions ([b7d5b62](https://github.com/Skndan/kuber/commit/b7d5b62ac4dafd28e4cc6fa6493ef6d239fb44e9))
- **budget:** roll over every budget with its category limits ([61f39df](https://github.com/Skndan/kuber/commit/61f39dfdeaca49f351b6d4ac8a7c5fb93bacf1e6))
- **budget:** count expenses on the first and last day of a period ([6dae946](https://github.com/Skndan/kuber/commit/6dae946484490f245cef3bc834ed196cb3fe0b81))
- **session:** wrap splash view content in SafeArea ([f3afaf0](https://github.com/Skndan/kuber/commit/f3afaf032f6e8d6d17b639d10f7f08795db9cc87))
- **transaction:** keep optional fields when editing ([b08bcc1](https://github.com/Skndan/kuber/commit/b08bcc16252d49001004f2ef7315ba225c2bd2fa))
- **command:** allow starting commands from initState ([9366b01](https://github.com/Skndan/kuber/commit/9366b01c5647eaf8b36df55b61fd9387318723aa))
- **home:** load the budget card after the first frame ([b9ac66a](https://github.com/Skndan/kuber/commit/b9ac66a696f52ef9e4abdad83863bae478849712))
- **transaction:** keep balances and budgets in sync ([72e8a6b](https://github.com/Skndan/kuber/commit/72e8a6b7d6090136451ec6dc6dbd4f3dbfa063f7))
- **budget:** apply all category changes together ([4adf5ec](https://github.com/Skndan/kuber/commit/4adf5ec4a13dfe90716f5ce18238f8db5d8774f5))
- **budget:** save edits to an active budget ([3f1e56a](https://github.com/Skndan/kuber/commit/3f1e56aaf4865a9cdd692a9b9196d8ba8d1a0eeb))

### Other changes

- remove Supabase and Google Sign-In for clean startup (K-08) ([3ac78d3](https://github.com/Skndan/kuber/commit/3ac78d39b50b3b974a0bc5b25ca5761c5a270abf))
- add comprehensive test suite and CI coverage gate for K-07 ([111c3e1](https://github.com/Skndan/kuber/commit/111c3e1951acf3aabecb94b0e23ebd873f0ceac9))
- update Flutter API usages, color opacities, and dependencies ([2a33fd2](https://github.com/Skndan/kuber/commit/2a33fd289cd88fc27ae44fa698c1326651d3fc85))
- mark K-05 and K-06 as complete in backlog ([1ec9ece](https://github.com/Skndan/kuber/commit/1ec9ece2e3fb6f5289a7fe788c18b1b63eaa2000))
- update backlog and test coverage report ([51a5b43](https://github.com/Skndan/kuber/commit/51a5b4350036fbb8c343ccc6c11a7db418af755b))
- add money logic plan ([fe3b7d1](https://github.com/Skndan/kuber/commit/fe3b7d1ed65ce94540421fe277490940111a7939))
- add .ignore file to include graft directory in ripgrep ([d8b319c](https://github.com/Skndan/kuber/commit/d8b319caca600d02575456823150c635969410c7))
- remove GitHub Actions workflow configuration ([a471724](https://github.com/Skndan/kuber/commit/a47172467365eb4548f418ec60a97dd336954b16))
- mark initial release backlog tasks as complete ([6ad54ca](https://github.com/Skndan/kuber/commit/6ad54ca8acdbcc1cd2d63656d073fe086cdc1635))
- **env:** add Neon Auth configuration variables to example environment ([b154879](https://github.com/Skndan/kuber/commit/b154879b86bcb78e6ebaec465f3d4d96b026def3))
- **deps:** update freerasp for 16 KB page support ([139924b](https://github.com/Skndan/kuber/commit/139924be30d6ab642d6ed78f88a60b9f220cc046))
- **deps:** remove Isar packages ([e1a0c1d](https://github.com/Skndan/kuber/commit/e1a0c1dfb6ef5396c2140c4abc0f321d2a1a65c0))
- **database:** add Drift schema with sync columns ([24a35c6](https://github.com/Skndan/kuber/commit/24a35c6fa022f712ae2e6f5074dbf36d30cc76a9))
- **money:** add integer paise amounts and UUID ids ([d393c01](https://github.com/Skndan/kuber/commit/d393c010ccfce66a1825c78d892e91287987cd00))
- add Drift database plan ([d3b492c](https://github.com/Skndan/kuber/commit/d3b492c177521a2a5cc981674fd64f412f7d4b1a))
- **architecture:** enforce layer boundaries ([e70d6f9](https://github.com/Skndan/kuber/commit/e70d6f98f9668266893f0806fd5feebf67e205e3))
- **profile:** move auth, feedback and settings behind repositories ([bef7ba1](https://github.com/Skndan/kuber/commit/bef7ba1e8ec4c96beafd22c5d7dd19b9739babe7))
- **home:** load dashboard data through use cases ([7fda7e4](https://github.com/Skndan/kuber/commit/7fda7e47053a89a779d44f051d49b42659ce680a))
- **transaction:** move saves into use cases ([b3d5df3](https://github.com/Skndan/kuber/commit/b3d5df375730d33bda80166398b4b6d62a3b9391))
- **budget:** move budget logic into use cases ([7dded90](https://github.com/Skndan/kuber/commit/7dded90f15622232b44d52f5a982870ca9c041e3))
- **account:** move account and category data behind repositories ([2399d03](https://github.com/Skndan/kuber/commit/2399d036faedea38790e1adf73cee49f4fc2e9dc))
- **session:** add session and onboarding use cases ([f49698b](https://github.com/Skndan/kuber/commit/f49698b837cd39d80c1e720567482234cab8f11e))
- **di:** scope view models to routes with provider ([0c416e3](https://github.com/Skndan/kuber/commit/0c416e31e4f16a665fe471433f76a74489cab75a))
- **router:** replace navigator routes with go_router ([f8d096c](https://github.com/Skndan/kuber/commit/f8d096c0dcad6fd45b6031a75509f12d890561ed))
- add go_router architecture plan ([cae0e01](https://github.com/Skndan/kuber/commit/cae0e0137b73bca35ba5f027fd8b54af84b5bfb4))
- **core:** add command pattern and page-owned view models ([5edae3c](https://github.com/Skndan/kuber/commit/5edae3ca7bd0a5d942aba19ce53cf118a6ec5d83))
- add automated release workflow and scripts ([8ecf341](https://github.com/Skndan/kuber/commit/8ecf34140f5e2e99adb7ba1127894a963004a729))
- upgrade dependencies and Flutter project configurations ([11cb52b](https://github.com/Skndan/kuber/commit/11cb52ba1506012e5453fd9fce171ebcb4f456f6))
