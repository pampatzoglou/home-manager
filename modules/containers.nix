{ config, lib, pkgs, ... }:

# Podman (replacing Docker Desktop) with gVisor as an opt-in sandbox runtime.
#
# On macOS all containers run in one Linux VM (podman allows only one machine running at a
# time). gVisor puts a user-space kernel between a container and that VM's kernel.
# The macOS podman client can't select a runtime (no --runtime; the Docker API ignores
# HostConfig.Runtime), so `podman-sandbox` runs podman inside the VM with a gVisor-only
# config override:
#   podman-sandbox run --rm -it alpine
let
  machineName = "podman-machine-default";
  podman = lib.getExe config.services.podman.package;

  # gVisor publishes Linux binaries only; the VM runs them from the host through the /Users
  # mount, so the Mac never executes them. Bump `version` + hash together.
  gvisor = pkgs.stdenvNoCC.mkDerivation rec {
    pname = "gvisor-bin";
    version = "20261214";
    src = pkgs.fetchurl {
      url = "https://storage.googleapis.com/gvisor/releases/release/${version}/aarch64/gvisor.tar.bz2";
      # Matches the published gvisor.tar.bz2.sha512
      hash = "sha512-Cvx3j4+5cCLbfeb4yr/4LC2eWIs2MBJmNPKy4MPz6X3HaZTuAV+tCj1hE4bqRF6f202E2vymNSjCmrvR/LbwnQ==";
    };
    sourceRoot = ".";
    dontFixup = true; # Linux ELF binaries: nothing to patch on Darwin
    installPhase = ''
      mkdir -p $out
      cp -R runsc gvisor-bin $out/
    '';
  };

  # Real files (not store symlinks): the VM mounts /Users but not /nix/store.
  gvisorDir = "${config.home.homeDirectory}/.local/share/gvisor";

  # Applied only to podman-sandbox invocations via CONTAINERS_CONF_OVERRIDE. SELinux labels
  # are off because gVisor rejects them; normal containers keep them.
  sandboxConf = pkgs.writeText "sandbox.conf" ''
    [containers]
    label = false

    [engine]
    runtime = "runsc"

    [engine.runtimes]
    runsc = ["${gvisorDir}/runsc"]
  '';

  # Runs rootful podman inside the VM, so sandboxed containers also show up in `podman ps`.
  podmanSandbox = pkgs.writeShellScriptBin "podman-sandbox" ''
    set -eu
    exec ${podman} machine ssh ${machineName} -- \
      sudo CONTAINERS_CONF_OVERRIDE=${gvisorDir}/sandbox.conf podman "$(printf '%q ' "$@")"
  '';

  # Lets docker-only tools (devcontainers CLI, scripts, `docker compose`) drive podman.
  dockerShim = pkgs.writeShellScriptBin "docker" ''exec ${podman} "$@"'';
in
lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
  services.podman = {
    enable = true;
    useDefaultMachine = false;
    machines.${machineName} = {
      # Rootful: kind needs it on macOS. The VM is still the boundary to the Mac.
      rootful = true;
      cpus = 4;
      memory = 8192;
      diskSize = 60;
      autoStart = true;
    };
  };

  home.packages = [
    dockerShim
    podmanSandbox
    pkgs.docker-compose # provider behind `podman compose` / `docker compose`
  ];

  home.sessionVariables = {
    # Docker-API clients (skaffold, tilt, testcontainers, lazydocker, docker-compose).
    # TMPDIR already ends in '/'.
    DOCKER_HOST = "unix://\${TMPDIR}podman/${machineName}-api.sock";
    KIND_EXPERIMENTAL_PROVIDER = "podman";
  };

  # GUI apps launched from the Dock/Spotlight (VS Code, Zed, Postman) don't read the shell's
  # session variables; publish the same values to launchd at login for apps started after it.
  launchd.agents.container-env = {
    enable = true;
    config = {
      ProgramArguments = [
        "/bin/sh"
        "-c"
        ''
          launchctl setenv DOCKER_HOST "unix://$(getconf DARWIN_USER_TEMP_DIR)podman/${machineName}-api.sock"
          launchctl setenv KIND_EXPERIMENTAL_PROVIDER podman
        ''
      ];
      RunAtLoad = true;
    };
  };

  home.activation = {
    installGvisor = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      if [ "$(cat "${gvisorDir}/.source" 2>/dev/null)" != "${gvisor}" ]; then
        run rm -rf "${gvisorDir}"
        run mkdir -p "${gvisorDir}"
        run cp -R ${gvisor}/. "${gvisorDir}/"
        run chmod -R u+w "${gvisorDir}"
        [ -n "''${DRY_RUN:-}" ] || echo "${gvisor}" > "${gvisorDir}/.source"
      fi
      run install -m 0644 ${sandboxConf} "${gvisorDir}/sandbox.conf"
    '';
  };
}
