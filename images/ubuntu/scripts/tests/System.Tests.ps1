# The $env:AGENT_NAME and $env:RUNNER_NAME are predefined variables for the ADO pipelines and for the GitHub actions respectively.
# If the test is running on the ADO pipeline or on the GitHub actions, the test will be skipped
Describe "Disk free space" -Skip:(-not [String]::IsNullOrEmpty($env:AGENT_NAME) -or -not [String]::IsNullOrEmpty($env:RUNNER_NAME)) {
    It "Image has enough free space" {
        $diskInfo = Get-PSDrive "/"
        $totalSpaceGB = [math]::Floor(($diskInfo.Used + $diskInfo.Free) / 1GB)
        $freeSpaceGB = [math]::Floor($diskInfo.Free / 1GB)
        Write-Host "  [i] Disk size: ${totalSpaceGB} GB; Free space: ${freeSpaceGB} GB"
        $freeSpaceGB | Should -BeGreaterOrEqual 17
    }
}

Describe "Azure resource disk mount timeout" {
    It "cloud-init drop-in exists" {
        "/etc/cloud/cloud.cfg.d/99-azure-resource-disk-timeout.cfg" | Should -Exist
    }

    It "caps the resource-disk mount wait so boot is not delayed when the disk is absent" {
        $content = Get-Content "/etc/cloud/cloud.cfg.d/99-azure-resource-disk-timeout.cfg" -Raw
        $content | Should -Match 'x-systemd\.device-timeout=1s'
    }
}

Describe "fwupd removed" {
    It "Is not present on box" {
        $systemctlOutput = & systemctl list-units fwupd-refresh.timer --no-legend
        # When disabled the output looks like this:
        #❯ systemctl list-units fwupd-refresh.timer --no-legend
        #● fwupd-refresh.timer masked failed failed fwupd-refresh.timer
        # When enabled the output looks like this:
        #❯ systemctl list-units fwupd-refresh.timer --no-legend
        #fwupd-refresh.timer loaded active waiting Refresh fwupd metadata regularly
        $systemctlOutput | Should -Not -Match "active"
    }
}

# https://github.com/actions/runner-images/issues/14777
Describe "tmp.mount masked" -Skip:(-not (Test-IsUbuntu26)) {
    It "tmp.mount is masked" {
        & systemctl is-enabled tmp.mount | Should -Be "masked"
    }

    It "/tmp is not mounted as tmpfs" {
        & findmnt -n -o FSTYPE /tmp | Should -Not -Be "tmpfs"
    }
}

# https://github.com/actions/runner-images/issues/15177
Describe "/tmp emptied at boot" {
    It "tmpfiles rule for /tmp is D" {
        $rule = & systemd-tmpfiles --cat-config | Where-Object { $_ -match '^[^#\s]\S*\s+/tmp\s' }
        $rule | Should -Match '^D\s+/tmp\s'
    }

    It "/var/tmp rule is kept" -Skip:(-not (Test-IsUbuntu26)) {
        $rule = & systemd-tmpfiles --cat-config | Where-Object { $_ -match '^[^#\s]\S*\s+/var/tmp\s' }
        $rule | Should -Not -BeNullOrEmpty
    }
}

# https://github.com/actions/runner-images/issues/15108
# Kernel parameters set in configure-environment.sh must be applied after reboot
Describe "Kernel parameters" {
    It "<Name> is <Value>" -TestCases @(
        @{ Name = "fs.inotify.max_user_watches"; Value = "655360" }
        @{ Name = "fs.inotify.max_user_instances"; Value = "1280" }
        @{ Name = "vm.mmap_rnd_bits"; Value = "28" }
    ) {
        (sudo sysctl -n $Name) | Should -Be $Value
    }

    It "vm.max_map_count is at least 262144" {
        [int](sudo sysctl -n vm.max_map_count) | Should -BeGreaterOrEqual 262144
    }
}

# https://github.com/actions/runner-images/issues/13770
# Linux kernel 6.17 changed read_ahead_kb from 128 to 4096 on Azure VMs, causing I/O thrashing
Describe "ReadAhead udev rule" -Skip:(Test-IsUbuntu22) {
    It "udev rule file exists" {
        "/etc/udev/rules.d/99-readahead.rules" | Should -Exist
    }

    It "udev rule covers SCSI and NVMe devices with correct read_ahead_kb value" {
        $content = Get-Content "/etc/udev/rules.d/99-readahead.rules" -Raw
        $content | Should -Match 'KERNEL=="sd\*\|nvme\*n\*"'
        $content | Should -Match 'ATTR\{queue/read_ahead_kb\}="128"'
    }

    # In the Docker build, /sys/block reflects the build host's disks.
    It "All SCSI and NVMe devices have read_ahead_kb set to 128" -Skip:($env:IMAGE_BUILD_TARGET -eq "docker") {
        $devices = Get-ChildItem "/sys/block/sd*/queue/read_ahead_kb", "/sys/block/nvme*n*/queue/read_ahead_kb" -ErrorAction SilentlyContinue
        $devices | Should -Not -BeNullOrEmpty -Because "there should be at least one sd* or nvme* block device"
        foreach ($dev in $devices) {
            $value = (Get-Content $dev.FullName).Trim()
            $value | Should -Be "128" -Because "read_ahead_kb for $($dev.FullName) should be 128 to prevent I/O thrashing"
        }
    }
}

# The Docker build does not configure GRUB or boot its own kernel and root filesystem.
Describe "Root filesystem performance options" -Skip:($env:IMAGE_BUILD_TARGET -eq "docker") {
    It "GRUB drop-in sets the root filesystem mount options" {
        $content = Get-Content "/etc/default/grub.d/99-runner-performance.cfg" -Raw
        $content | Should -Match "rootflags=nobarrier,data=writeback,journal_async_commit,commit=30"
    }

    It "Kernel command line contains the root filesystem mount options" {
        $cmdline = & cat /proc/cmdline
        $cmdline | Should -Match "rootflags=nobarrier,data=writeback,journal_async_commit,commit=30"
    }

    It "Root filesystem is mounted with the relaxed durability options" {
        $mountOptions = (findmnt --noheadings --first-only --output OPTIONS --target /) -split ","
        $mountOptions | Should -Contain "data=writeback"
        $mountOptions | Should -Contain "commit=30"
    }

    # https://github.com/actions/runner-images/issues/15509
    It "Root filesystem is mounted without discard" {
        $mountOptions = (findmnt --noheadings --first-only --output OPTIONS --target /) -split ","
        $mountOptions | Should -Not -Contain "discard"
    }
}

Describe "Dpkg options" {
    It "Package unpacking is configured with --force-unsafe-io" {
        $dpkgOptions = (apt-config dump "Dpkg::Options") -join "`n"
        $dpkgOptions | Should -Match "--force-unsafe-io"
    }
}
