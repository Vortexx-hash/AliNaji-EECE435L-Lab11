#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.."
if [[ $(dpkg --print-architecture) != amd64 ]]; then
    echo 'The Lab 11 DEB must be built on amd64 Debian or Ubuntu.' >&2
    exit 1
fi

stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
package_root="$stage/helloworld"
package='build/packages/helloworld_Ali_Naji.deb'

install -d "$package_root/DEBIAN" "$package_root/usr/local/bin" \
    "$package_root/usr/share/doc/helloworld" build/packages
install -m 0644 packaging/debian/DEBIAN/control "$package_root/DEBIAN/control"
install -m 0644 README.md docs/user_guide.txt "$package_root/usr/share/doc/helloworld/"
gcc -Wall -Wextra -Werror -O2 -o "$stage/helloworld-bin" src/linux/helloworld.c
install -m 0755 "$stage/helloworld-bin" "$package_root/usr/local/bin/helloworld"

set -x
dpkg-deb --root-owner-group -b "$package_root" "$package"
set +x
