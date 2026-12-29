| Announcements |
|-|
| [[macOS] The macOS 15 Sequoia based runner images will begin deprecation on August 2 and will be fully unsupported by November 29, 2027](https://github.com/actions/runner-images/issues/15456) |
| [[macOS] Xcode 27 is now generally available](https://github.com/actions/runner-images/issues/15397) |
| [[macOS] Azure DevOps macOS 14 Intel runners extended through November 23, 2026](https://github.com/actions/runner-images/issues/15226) |
| [[macOS] macOS 14 Sonoma retirement: GitHub Actions and ADO arm64 on November 2; ADO Intel on November 23](https://github.com/actions/runner-images/issues/13518) |
***
# macOS 27
- OS Version: macOS 27.0.1 (26A434)
- Kernel Version: Darwin 27.0.0
- Image Version: 20261216.0451.1

## Installed Software

### Language and Runtime
- .NET Core SDK: 8.0.134, 8.0.206, 8.0.319, 8.0.428, 9.0.124, 9.0.205, 9.0.321, 10.0.116, 10.0.204, 10.0.303, 10.0.405, 11.0.101
- Bash 3.2.57(1)-release
- Clang/LLVM 21.0.0
- Clang/LLVM (Homebrew) 20.1.8 - available on `$(brew --prefix llvm@20)/bin/clang`
- GCC 13 (Homebrew GCC 13.4.0) - available by `gcc-13` alias
- GCC 14 (Homebrew GCC 14.4.0) - available by `gcc-14` alias
- GCC 15 (Homebrew GCC 15.3.0) - available by `gcc-15` alias
- GNU Fortran 13 (Homebrew GCC 13.4.0) - available by `gfortran-13` alias
- GNU Fortran 14 (Homebrew GCC 14.4.0) - available by `gfortran-14` alias
- GNU Fortran 15 (Homebrew GCC 15.3.0) - available by `gfortran-15` alias
- Kotlin 2.5.0
- Node.js 24.24.0
- Perl 5.44.0
- Python3 3.15.3
- Ruby 3.4.13

### Package Management
- Bundler 4.1.2
- Carthage 0.40.0
- CocoaPods 1.17.0
- Homebrew 7.0.21
- NPM 11.21.3
- Pip3 26.3 (python 3.15)
- Pipx 1.21.4
- RubyGems 4.1.2
- Vcpkg 2026 (build from commit 0e76439d21)
- Yarn 1.22.22

### Project Management
- Apache Ant 1.10.18
- Apache Maven 3.10.3
- Gradle 9.9.4

### Utilities
- 7-Zip 17.05
- aria2 1.37.0
- azcopy 10.34.2
- bazel 9.3.3
- bazelisk 1.31.0
- bsdtar 3.5.3 - available by 'tar' alias
- Curl 8.7.1
- Git 2.56.1
- Git LFS 3.8.1
- GitHub CLI 2.107.0
- GNU Tar 1.35 - available by 'gtar' alias
- GNU Wget 1.25.0
- gpg (GnuPG) 2.5.24
- jq 1.8.2
- OpenSSL 4.1.1 1 Dec 2026 (Library: OpenSSL 4.1.1 1 Dec 2026)
- OpenSSL (openssl@3) 3.5.10 1 Dec 2026 (Library: OpenSSL 3.5.10 1 Dec 2026) - available on `/opt/homebrew/opt/openssl@3/bin/openssl`
- Packer 1.16.3
- pkgconf 3.0.11
- Unxip 3.3
- yq 4.55.1
- zstd 1.6.0
- Ninja 1.13.2

### Tools
- AWS CLI 2.44.1
- AWS SAM CLI 1.175.0
- AWS Session Manager CLI 1.2.896.0
- Azure CLI 2.94.1
- Azure CLI (azure-devops) 1.0.12
- Bicep CLI 0.50.24
- Cmake 4.5.1
- CodeQL Action Bundle 2.27.7
- Fastlane 2.243.0
- SwiftFormat 0.64.8
- Xcbeautify 3.2.1
- Xcode Command Line Tools 27.3.0.0.1796019205
- Xcodes 2.2.1

### Browsers
- Safari 27.0.1 (22625.1.29.11.28)
- SafariDriver 27.0.1 (22625.1.29.11.28)
- Google Chrome 159.0.8154.108
- Google Chrome for Testing 159.0.8154.107
- ChromeDriver 159.0.8154.107
- Microsoft Edge 159.0.4402.55
- Microsoft Edge WebDriver 159.0.4402.55
- Mozilla Firefox 162.0.1
- geckodriver 0.37.1
- Selenium server 4.55.0

#### Environment variables
| Name            | Value                                   |
| --------------- | --------------------------------------- |
| CHROMEWEBDRIVER | /usr/local/share/chromedriver-mac-arm64 |
| EDGEWEBDRIVER   | /usr/local/share/edge_driver            |
| GECKOWEBDRIVER  | /opt/homebrew/opt/geckodriver/bin       |

### Java
| Version                       | Environment Variable |
| ----------------------------- | -------------------- |
| 11.0.33+100000001             | JAVA_HOME_11_arm64   |
| 17.0.21+100000002             | JAVA_HOME_17_arm64   |
| 21.0.13+100000002.0 (default) | JAVA_HOME_21_arm64   |
| 25.0.5+100000002.0            | JAVA_HOME_25_arm64   |

### Cached Tools

#### Ruby
- 3.2.11
- 3.3.14
- 3.4.13
- 4.0.10

#### Python
- 3.11.9
- 3.12.10
- 3.13.17
- 3.14.11
- 3.15.3

#### Node.js
- 22.24.0
- 24.24.0

#### Go
- 1.25.14
- 1.26.12
- 1.27.5

### Rust Tools
- Cargo 1.100.1
- Rust 1.100.1
- Rustdoc 1.100.1
- Rustup 1.29.3

#### Packages
- Clippy 0.1.100
- Rustfmt 1.11.0-stable

### PowerShell Tools
- PowerShell 7.6.11

#### PowerShell Modules
- Az: 15.6.1
- Pester: 5.9.0
- PSScriptAnalyzer: 1.25.0

### Xcode
| Version        | Build   | Path                                           | Symlinks                                                       |
| -------------- | ------- | ---------------------------------------------- | -------------------------------------------------------------- |
| 27.3           | 27C47   | /Applications/Xcode_27.3_Release_Candidate.app | /Applications/Xcode_27.3.0.app<br>/Applications/Xcode_27.3.app |
| 27.2           | 27B52   | /Applications/Xcode_27.2.app                   | /Applications/Xcode_27.2.0.app                                 |
| 27.1 (default) | 27A9275 | /Applications/Xcode_27.1.app                   | /Applications/Xcode_27.1.0.app<br>/Applications/Xcode.app      |
| 27.0           | 27A266a | /Applications/Xcode_27.app                     | /Applications/Xcode_27.0.0.app<br>/Applications/Xcode_27.0.app |

#### Installed SDKs
| SDK                       | SDK Name             | Xcode Version |
| ------------------------- | -------------------- | ------------- |
| macOS 27.0                | macosx27.0           | 27.0, 27.1    |
| macOS 27.2                | macosx27.2           | 27.2          |
| macOS 27.3                | macosx27.3           | 27.3          |
| iOS 27.0                  | iphoneos27.0         | 27.0          |
| iOS 27.1                  | iphoneos27.1         | 27.1          |
| iOS 27.2                  | iphoneos27.2         | 27.2          |
| iOS 27.3                  | iphoneos27.3         | 27.3          |
| Simulator - iOS 27.0      | iphonesimulator27.0  | 27.0          |
| Simulator - iOS 27.1      | iphonesimulator27.1  | 27.1          |
| Simulator - iOS 27.2      | iphonesimulator27.2  | 27.2          |
| Simulator - iOS 27.3      | iphonesimulator27.3  | 27.3          |
| tvOS 27.0                 | appletvos27.0        | 27.0, 27.1    |
| tvOS 27.2                 | appletvos27.2        | 27.2          |
| tvOS 27.3                 | appletvos27.3        | 27.3          |
| Simulator - tvOS 27.0     | appletvsimulator27.0 | 27.0, 27.1    |
| Simulator - tvOS 27.2     | appletvsimulator27.2 | 27.2          |
| Simulator - tvOS 27.3     | appletvsimulator27.3 | 27.3          |
| watchOS 27.0              | watchos27.0          | 27.0, 27.1    |
| watchOS 27.2              | watchos27.2          | 27.2          |
| watchOS 27.3              | watchos27.3          | 27.3          |
| Simulator - watchOS 27.0  | watchsimulator27.0   | 27.0, 27.1    |
| Simulator - watchOS 27.2  | watchsimulator27.2   | 27.2          |
| Simulator - watchOS 27.3  | watchsimulator27.3   | 27.3          |
| visionOS 27.0             | xros27.0             | 27.0, 27.1    |
| visionOS 27.2             | xros27.2             | 27.2          |
| visionOS 27.3             | xros27.3             | 27.3          |
| Simulator - visionOS 27.0 | xrsimulator27.0      | 27.0, 27.1    |
| Simulator - visionOS 27.2 | xrsimulator27.2      | 27.2          |
| Simulator - visionOS 27.3 | xrsimulator27.3      | 27.3          |
| DriverKit 27.0            | driverkit27.0        | 27.0, 27.1    |
| DriverKit 27.2            | driverkit27.2        | 27.2          |
| DriverKit 27.3            | driverkit27.3        | 27.3          |

#### Installed Simulators
| Name          | OS   | Simulators                                                                                                                                                                                                           |
| ------------- | ---- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| iOS 27.0      | 27.0 | iPhone 17<br>iPhone 17e<br>iPhone 18 Pro<br>iPhone 18 Pro Max<br>iPhone Air<br>iPad (A16)<br>iPad Air 11-inch (M4)<br>iPad Air 13-inch (M4)<br>iPad mini (A17 Pro)<br>iPad Pro 11-inch (M5)<br>iPad Pro 13-inch (M5) |
| iOS 27.1      | 27.1 | iPhone Duo                                                                                                                                                                                                           |
| iOS 27.2      | 27.2 | iPhone 17<br>iPhone 17e<br>iPhone 18 Pro<br>iPhone 18 Pro Max<br>iPhone Air<br>iPad (A16)<br>iPad Air 11-inch (M4)<br>iPad Air 13-inch (M4)<br>iPad mini (A20 Pro)<br>iPad Pro 11-inch (M5)<br>iPad Pro 13-inch (M5) |
| iOS 27.2      | 27.2 | iPhone Duo                                                                                                                                                                                                           |
| tvOS 27.0     | 27.0 | Apple TV 4K (3rd generation)<br>Apple TV 4K (3rd generation) (at 1080p)                                                                                                                                              |
| tvOS 27.2     | 27.2 | Apple TV 4K (4th generation)<br>Apple TV 4K (4th generation) (at 1080p)                                                                                                                                              |
| watchOS 27.0  | 27.0 | Apple Watch SE 3 (40mm)<br>Apple Watch SE 3 (44mm)<br>Apple Watch Series 12 (42mm)<br>Apple Watch Series 12 (46mm)<br>Apple Watch Ultra 4 (49mm)                                                                     |
| watchOS 27.2  | 27.2 | Apple Watch SE 3 (40mm)<br>Apple Watch SE 3 (44mm)<br>Apple Watch Series 12 (42mm)<br>Apple Watch Series 12 (46mm)<br>Apple Watch Ultra 4 (49mm)                                                                     |
| visionOS 27.0 | 27.0 | Apple Vision Pro                                                                                                                                                                                                     |
| visionOS 27.2 | 27.2 | Apple Vision Pro                                                                                                                                                                                                     |

### Android
| Package Name               | Version                                                                                                                                                                                                                                                                                                                                                                                                        |
| -------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Android Command Line Tools | 16.0                                                                                                                                                                                                                                                                                                                                                                                                           |
| Android Emulator           | 37.3.10                                                                                                                                                                                                                                                                                                                                                                                                        |
| Android SDK Build-tools    | 37.0.0<br>36.0.0 36.1.0<br>35.0.0 35.0.1                                                                                                                                                                                                                                                                                                                                                                       |
| Android SDK Platforms      | android-38.0-beta1 (rev 1)<br>android-37.2-ext25 (rev 1)<br>android-37.2-beta3 (rev 3)<br>android-37.2-beta2 (rev 2)<br>android-37.2-beta1 (rev 1)<br>android-37.2 (rev 2)<br>android-37.1 (rev 1)<br>android-37.0 (rev 2)<br>android-36.1 (rev 1)<br>android-36-ext19 (rev 1)<br>android-36-ext18 (rev 1)<br>android-36 (rev 2)<br>android-35-ext15 (rev 1)<br>android-35-ext14 (rev 1)<br>android-35 (rev 2) |
| Android SDK Platform-Tools | 37.0.3                                                                                                                                                                                                                                                                                                                                                                                                         |
| Android SDK Tools          | 26.1.1                                                                                                                                                                                                                                                                                                                                                                                                         |
| Android Support Repository | 47.0.0                                                                                                                                                                                                                                                                                                                                                                                                         |
| CMake                      | 3.31.5<br>4.1.2                                                                                                                                                                                                                                                                                                                                                                                                |
| Google Play services       | 49                                                                                                                                                                                                                                                                                                                                                                                                             |
| Google Repository          | 58                                                                                                                                                                                                                                                                                                                                                                                                             |
| NDK                        | 27.3.13750724 (default)<br>28.2.13676358<br>29.0.14206865                                                                                                                                                                                                                                                                                                                                                      |

#### Environment variables
| Name                    | Value                                               |
| ----------------------- | --------------------------------------------------- |
| ANDROID_HOME            | /Users/runner/Library/Android/sdk                   |
| ANDROID_NDK             | /Users/runner/Library/Android/sdk/ndk/27.3.13750724 |
| ANDROID_NDK_HOME        | /Users/runner/Library/Android/sdk/ndk/27.3.13750724 |
| ANDROID_NDK_LATEST_HOME | /Users/runner/Library/Android/sdk/ndk/29.0.14206865 |
| ANDROID_NDK_ROOT        | /Users/runner/Library/Android/sdk/ndk/27.3.13750724 |
| ANDROID_SDK_ROOT        | /Users/runner/Library/Android/sdk                   |

### Miscellaneous
- Tcl/Tk 8.6.18

