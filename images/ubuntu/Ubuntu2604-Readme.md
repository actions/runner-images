| Announcements |
|-|
| [[All OSs] Removal of .NET 9 from runner images](https://github.com/actions/runner-images/issues/15552) |
| [[Ubuntu] The Ubuntu 22 based runner images will begin deprecation on September 17th and will be fully unsupported by April 17th for GitHub Actions and Azure DevOps](https://github.com/actions/runner-images/issues/14254) |
***
# Ubuntu 26.04
- OS Version: 26.04.1 LTS
- Kernel Version: 7.0.0-1024-azure (AWS:  7.0.0-1021-aws)
- Image Version: 20261220.41.1
- Systemd version: 259.9-0ubuntu0.1

## Installed Software

### Language and Runtime
- Bash 5.3.9(1)-release
- Clang: 20.1.8, 21.1.8, 22.1.2
- Clang-format: 20.1.8, 21.1.8, 22.1.2
- Clang-tidy: 20.1.8, 21.1.8, 22.1.2
- Dash 0.5.12-12ubuntu3
- GNU C++: 13.4.0, 14.3.0, 15.2.0
- GNU Fortran: 13.4.0, 14.3.0, 15.2.0
- Kotlin 2.5.0
- Node.js 24.24.0
- Perl 5.40.1
- Python 3.14.4
- Ruby 3.3.8
- Swift 6.4.4

### Package Management
- cpan 1.64
- Helm 4.3.3
- Homebrew 7.0.21
- Npm 11.21.3
- Pip 25.1.1
- Pip3 25.1.1
- Pipx 1.17.10
- RubyGems 3.6.7
- Vcpkg (build from commit e4e116f290)
- Yarn 1.22.22

#### Environment variables
| Name                    | Value                  |
| ----------------------- | ---------------------- |
| CONDA                   |                        |
| VCPKG_INSTALLATION_ROOT | /usr/local/share/vcpkg |

#### Homebrew note
```
Location: /home/linuxbrew
Note: Homebrew is pre-installed on image but not added to PATH.
run the eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)" command
to accomplish this.
```

### Project Management
- Ant 1.10.15
- Gradle 9.9.4
- Maven 3.9.15

### Tools
- Ansible 2.22.1
- AzCopy 10.34.4 - available by `azcopy` and `azcopy10` aliases
- Bazel 9.4.0
- Bazelisk 1.28.1
- Bicep 0.50.24
- Buildah 1.42.1
- CMake 4.5.2
- CodeQL Action Bundle 2.27.7
- Docker Amazon ECR Credential Helper 0.13.0
- Docker Compose 5.1.3
- Docker-Buildx 0.39.1
- Docker Client 29.4.2
- Docker Server 29.4.2
- Git 2.56.1
- Git LFS 3.8.1
- Git-ftp 1.6.0
- jq 1.8.1
- Kind 0.33.0
- Kubectl 1.38.0
- Kustomize 5.8.3
- Minikube 1.39.0
- n 12.0.0
- nvm 0.42.0
- OpenSSL 3.5.5-1ubuntu3.8
- Packer 1.16.3
- Podman 5.7.0
- Skopeo 1.21.0-dev
- yamllint 1.38.0
- yq 4.55.1
- zstd 1.6.0
- Ninja 1.13.2

### CLI Tools
- AWS CLI 2.44.5
- AWS CLI Session Manager Plugin 1.2.936.0
- AWS SAM CLI 1.175.0
- Azure CLI 2.94.1
- Azure CLI (azure-devops) 1.0.12
- GitHub CLI 2.108.0
- Google Cloud CLI 596.0.1

### Java
| Version            | Environment Variable |
| ------------------ | -------------------- |
| 11.0.33+1          | JAVA_HOME_11_X64     |
| 17.0.21+2          | JAVA_HOME_17_X64     |
| 21.0.13+2          | JAVA_HOME_21_X64     |
| 25.0.5+2 (default) | JAVA_HOME_25_X64     |

### PHP Tools
- PHP: 8.5.4
- Composer 2.11.4
- PHPUnit 8.5.57
```
Both Xdebug and PCOV extensions are installed, but only Xdebug is enabled.
```

### Haskell Tools
- Cabal 3.18.2.0
- GHC 9.14.2
- GHCup 0.2.7.1
- Stack 3.11.1

### Rust Tools
- Cargo 1.100.1
- Rust 1.100.1
- Rustdoc 1.100.1
- Rustup 1.29.4

#### Packages
- Rustfmt 1.11.0

### Browsers and Drivers
- Google Chrome 159.0.8154.112
- ChromeDriver 159.0.8154.112
- Chromium 159.0.8154.0
- Microsoft Edge 159.0.4402.72
- Microsoft Edge WebDriver 159.0.4402.72
- Selenium server 4.55.0
- Mozilla Firefox 162.0.1
- Geckodriver 0.37.1

#### Environment variables
| Name              | Value                                 |
| ----------------- | ------------------------------------- |
| CHROMEWEBDRIVER   | /usr/local/share/chromedriver-linux64 |
| EDGEWEBDRIVER     | /usr/local/share/edge_driver          |
| GECKOWEBDRIVER    | /usr/local/share/gecko_driver         |
| SELENIUM_JAR_PATH | /usr/share/java/selenium-server.jar   |

### .NET Tools
- .NET Core SDK: 8.0.134, 8.0.206, 8.0.319, 8.0.428, 9.0.124, 9.0.205, 9.0.321, 10.0.116, 10.0.204, 10.0.303, 10.0.405, 11.0.101
- nbgv 3.10.94+dea9a6c17c

### Databases
- sqlite3 3.46.1

#### PostgreSQL
- PostgreSQL 18.7
```
User: postgres
PostgreSQL service is disabled by default.
Use the following command as a part of your job to start the service: 'sudo systemctl start postgresql.service'
```

#### MySQL
- MySQL 8.4.13-0ubuntu0.26.04.1
```
User: root
Password: root
MySQL service is disabled by default.
Use the following command as a part of your job to start the service: 'sudo systemctl start mysql.service'
```

### Cached Tools

#### Go
- 1.25.14
- 1.26.12
- 1.27.5

#### Node.js
- 22.24.0
- 24.24.0
- 26.15.1

#### Python
- 3.11.18
- 3.12.16
- 3.13.18
- 3.14.11
- 3.15.3

#### PyPy
- 3.9.19 [PyPy 7.3.16]
- 3.10.16 [PyPy 7.3.19]
- 3.11.17 [PyPy 8.0.1]

#### Ruby
- 3.2.11
- 3.3.14
- 3.4.13
- 4.0.10

### PowerShell Tools
- PowerShell 7.6.11

#### PowerShell Modules
- Az: 15.6.1
- Microsoft.Graph: 2.42.0
- Pester: 5.9.0
- PSScriptAnalyzer: 1.25.0

### Web Servers
| Name    | Version | ConfigFile                | ServiceStatus | ListenPort |
| ------- | ------- | ------------------------- | ------------- | ---------- |
| apache2 | 2.4.66  | /etc/apache2/apache2.conf | inactive      | 80         |
| nginx   | 1.28.3  | /etc/nginx/nginx.conf     | inactive      | 80         |

### Android
| Package Name               | Version                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                           |
| -------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Android Command Line Tools | 20.0                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                              |
| Android SDK Build-tools    | 37.0.0<br>36.0.0 36.1.0<br>35.0.0 35.0.1<br>34.0.0                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                |
| Android SDK Platform-Tools | 37.0.3                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            |
| Android SDK Platforms      | android-38.0-beta2 (rev 2)<br>android-38.0-beta1 (rev 1)<br>android-37.2-ext25 (rev 1)<br>android-37.2-beta3 (rev 3)<br>android-37.2-beta2 (rev 2)<br>android-37.2-beta1 (rev 1)<br>android-37.2 (rev 2)<br>android-37.1 (rev 1)<br>android-37.0 (rev 2)<br>android-36.1 (rev 1)<br>android-36-ext19 (rev 1)<br>android-36-ext18 (rev 1)<br>android-36 (rev 2)<br>android-35-ext15 (rev 1)<br>android-35-ext14 (rev 1)<br>android-35 (rev 2)<br>android-34-ext8 (rev 1)<br>android-34-ext12 (rev 1)<br>android-34-ext11 (rev 1)<br>android-34-ext10 (rev 1)<br>android-34 (rev 3) |
| Android Support Repository | 47.0.0                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            |
| CMake                      | 3.31.5<br>4.1.2                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   |
| Google Play services       | 49                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                |
| Google Repository          | 58                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                |
| NDK                        | 27.3.13750724 (default)<br>29.0.14206865<br>30.0.16248370                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                         |

#### Environment variables
| Name                    | Value                                        |
| ----------------------- | -------------------------------------------- |
| ANDROID_HOME            | /usr/local/lib/android/sdk                   |
| ANDROID_NDK             | /usr/local/lib/android/sdk/ndk/27.3.13750724 |
| ANDROID_NDK_HOME        | /usr/local/lib/android/sdk/ndk/27.3.13750724 |
| ANDROID_NDK_LATEST_HOME | /usr/local/lib/android/sdk/ndk/30.0.16248370 |
| ANDROID_NDK_ROOT        | /usr/local/lib/android/sdk/ndk/27.3.13750724 |
| ANDROID_SDK_ROOT        | /usr/local/lib/android/sdk                   |

### Installed apt packages
| Name                   | Version                       |
| ---------------------- | ----------------------------- |
| 7zip                   | 26.00+dfsg-1                  |
| 7zip-rar               | 26.00+ds-1                    |
| acl                    | 2.3.2-2                       |
| aria2                  | 1.37.0+debian-4               |
| autoconf               | 2.72-3.1ubuntu2               |
| automake               | 1:1.18.1-3build1              |
| bind9-dnsutils         | 1:9.20.24-1ubuntu0.5          |
| binutils               | 2.46-3ubuntu2.2               |
| bison                  | 2:3.8.2+dfsg-1ubuntu0.26.04.1 |
| brotli                 | 1.2.0-3ubuntu0.1              |
| bzip2                  | 1.0.8-6ubuntu0.1              |
| coreutils              | 9.5-1ubuntu2+0.0.0\~ubuntu25  |
| curl                   | 8.18.0-1ubuntu2.9             |
| dbus                   | 1.16.2-2ubuntu4.1             |
| dpkg                   | 1.23.7ubuntu1.1               |
| dpkg-dev               | 1.23.7ubuntu1.1               |
| fakeroot               | 1.37.2-1                      |
| file                   | 1:5.46-5build2                |
| findutils              | 4.10.0-3build2                |
| flex                   | 2.6.4-8.2build2               |
| fonts-noto-color-emoji | 2.051-1build1                 |
| ftp                    | 20260211-1                    |
| g++                    | 4:15.2.0-5ubuntu1             |
| gcc                    | 4:15.2.0-5ubuntu1             |
| gnupg2                 | 2.4.8-4ubuntu3.2              |
| iproute2               | 6.19.0-1ubuntu1.1             |
| iputils-ping           | 3:20250605-1ubuntu1           |
| jq                     | 1.8.1-4ubuntu2.2              |
| libcrypt-dev           | 1:4.5.1-1                     |
| libicu-dev             | 78.2-2ubuntu1.1               |
| libjitterentropy3-dev  | 3.6.3-1                       |
| libnss3-tools          | 2:3.120-1ubuntu2.2            |
| libsqlite3-dev         | 3.46.1-9ubuntu0.5             |
| libssl-dev             | 3.5.5-1ubuntu3.8              |
| libtool                | 2.5.4-9                       |
| libyaml-dev            | 0.2.5-2build3                 |
| locales                | 2.43-2ubuntu2.8               |
| lz4                    | 1.10.0-8                      |
| m4                     | 1.4.21-1                      |
| make                   | 4.4.1-3                       |
| net-tools              | 2.10-2ubuntu1                 |
| netcat                 | 1.234-1                       |
| openssh-client         | 1:10.2p1-2ubuntu3.8           |
| parallel               | 20240222+ds-3                 |
| patchelf               | 0.18.0-1.4build1              |
| pigz                   | 2.8-1build1                   |
| pkg-config             | 2.5.1-4                       |
| pollinate              | 4.33-4ubuntu6                 |
| python-is-python3      | 3.13.3-1+build1               |
| rpm                    | 6.0.1-1build1                 |
| rsync                  | 3.5.2+ds1-2ubuntu0.26.04.1    |
| shellcheck             | 0.11.0-2                      |
| sqlite3                | 3.46.1-9ubuntu0.5             |
| ssh                    | 1:10.2p1-2ubuntu3.8           |
| sshpass                | 1.10-0.1build1                |
| sudo                   | 1.9.17p2-1ubuntu3.3           |
| swig                   | 4.4.0-1                       |
| systemd-coredump       | 259.9-0ubuntu0.1              |
| tar                    | 1.35+dfsg-4ubuntu0.5          |
| telnet                 | 0.17+2.7-2ubuntu1.1           |
| texinfo                | 7.2-5ubuntu2                  |
| time                   | 1.9-0.4                       |
| tk                     | 8.6.16build1                  |
| tree                   | 2.3.1-1                       |
| tzdata                 | 2026f-0ubuntu0.26.04.1        |
| unzip                  | 6.0-29ubuntu1                 |
| upx                    | 4.2.4-1.1build1               |
| wget                   | 1.25.0-2ubuntu4.5             |
| xvfb                   | 2:21.1.22-1ubuntu1.3          |
| xz-utils               | 5.8.3-1ubuntu0.1              |
| zip                    | 3.0-15ubuntu3.1               |
| zsync                  | 0.6.2-9                       |

