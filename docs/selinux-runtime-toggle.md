# AERIX SELinux runtime switch

AERIX keeps SELinux compiled into the kernel and **Enforcing by default**. The runtime switch changes only the current boot's enforcement mode.

## Commands

Run as root on the device:

```sh
sh /system/bin/aerix-selinux-toggle.sh status
sh /system/bin/aerix-selinux-toggle.sh off
sh /system/bin/aerix-selinux-toggle.sh on
```

- `on`: switches SELinux to Enforcing.
- `off`: switches SELinux to Permissive.
- `status`: prints the current mode.
- A reboot returns to the ROM's default Enforcing mode. The choice is deliberately not persisted.

## Safety and implementation notes

- Permissive mode is a troubleshooting/development escape hatch. It weakens Android's mandatory access controls and should not be used for normal operation.
- The helper requires root and verifies the resulting mode. It does not disable SELinux in the kernel, remove policy, alter the boot image, or change the default boot mode.
- The helper is a command-line control, not yet a Settings screen or Quick Settings tile. A privileged UI can call this helper in a later integration step.
- If the kernel or ROM build does not permit runtime mode changes, the command reports failure; it does not attempt a boot-time workaround.
- Keep SELinux enforcing for release builds and normal media-server use.

## Build requirements

The kernel configuration must retain:
- `CONFIG_SECURITY_SELINUX=y`
- `CONFIG_DEFAULT_SECURITY_SELINUX=y`
- `CONFIG_SECURITY_SELINUX_DEVELOP=y`

The last option enables SELinux development features, including runtime permissive/enforcing control on kernels that expose the normal SELinux interface. CI checks these symbols before the kernel build stage.
