{
  config,
  lib,
  pkgs,
  ...
}: let
  hosts = config.programs.ssh.connectionTelemetryHosts;
  openssh = config.programs.ssh.package;
  ssh = pkgs.writeShellScriptBin "ssh" ''
    while getopts ':46AaB:b:Cc:D:E:e:F:GgI:i:J:KkL:l:Mm:NnO:o:P:p:qR:S:sTtVvW:w:XxYyZ' option; do
      case "$option" in
        E|G|O|q|V|v|\?|:) exec ${openssh}/bin/ssh "$@" ;;
      esac
    done

    destination="''${!OPTIND}"
    host="''${destination##*@}"
    host="''${host%.}"
    tracked=false
    for peer in ${lib.escapeShellArgs hosts}; do
      if [[ "''${host,,}" == "''${peer,,}" ]]; then
        tracked=true
        break
      fi
    done
    if ! "$tracked"; then
      exec ${openssh}/bin/ssh "$@"
    fi

    state_dir="''${XDG_STATE_HOME:-$HOME/.local/state}/ssh-telemetry"
    log_dir=$(
      umask 077
      ${pkgs.coreutils}/bin/mkdir -p -- "$state_dir" &&
        ${pkgs.coreutils}/bin/mktemp -d -- "$state_dir/attempt.XXXXXXXX"
    ) || exec ${openssh}/bin/ssh "$@"
    trace="$log_dir/trace"
    fifo="$log_dir/debug"
    ${pkgs.coreutils}/bin/mkfifo -m 600 -- "$fifo" || exec ${openssh}/bin/ssh "$@"
    trap '${pkgs.coreutils}/bin/rm -f -- "$fifo"' EXIT

    agent=unset
    [[ -z "''${SSH_AUTH_SOCK:-}" ]] || agent=set
    printf 'start=%s pid=%s caller=%s host=%s agent_socket=%s\n' \
      "$(${pkgs.coreutils}/bin/date -Is)" "$$" "''${SSH_TELEMETRY_CALLER:-ssh}" "$host" "$agent" > "$trace"

    # Hold the FIFO open if SSH exits before opening its log.
    exec 3<>"$fifo" 4<"$fifo"
    (
      while IFS= read -r line; do
        line="''${line%$'\r'}"
        case "$line" in
          'debug1: Connecting to '*|'debug1: Connection established.'|\
          'debug1: Remote protocol version '*|'debug1: Authentications that can continue: '*|\
          'debug1: Offering public key:'*|'debug1: Server accepts key:'*|\
          'debug1: Authenticated to '*|'debug1: get_agent_identities:'*|\
          kex_exchange_identification:*|'Connection reset by '*|'Connection closed by '*|\
          'ssh: connect to host '*|*': Permission denied ('*|sign_and_send_pubkey:*)
            printf '%s\n' "$line" >> "$trace"
            ;;
        esac
        case "$line" in
          debug[123]:*) ;;
          *) printf '%s\n' "$line" >&2 ;;
        esac
      done
    ) <&4 3>&- 4<&- &
    reader=$!
    exec 4<&-
    ${openssh}/bin/ssh -v -E "$fifo" "$@" 3>&-
    result=$?
    exec 3>&-
    wait "$reader"
    printf 'end=%s exit=%s\n' "$(${pkgs.coreutils}/bin/date -Is)" "$result" >> "$trace"
    exit "$result"
  '';
  scp = pkgs.writeShellScriptBin "scp" ''
    # Honor a transport program selected by the caller.
    while getopts ':346ABCc:D:F:i:J:l:Oo:P:pqRrS:TvX:' option; do
      case "$option" in
        S|\?|:) exec ${openssh}/bin/scp "$@" ;;
      esac
    done
    export SSH_TELEMETRY_CALLER=scp
    exec ${openssh}/bin/scp -S ${ssh}/bin/ssh "$@"
  '';
in {
  options.programs.ssh.connectionTelemetryHosts = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [];
    description = "SSH destination names and addresses to trace under XDG_STATE_HOME/ssh-telemetry.";
  };

  config.environment.systemPackages = lib.mkIf (hosts != []) [
    (lib.hiPrio ssh)
    (lib.hiPrio scp)
  ];

  config.services.openssh = {
    enable = true;
    ports = [22];
    settings = {
      # Carry the originating terminal's Flyline preference across SSH hops.
      AcceptEnv = ["FLYLINE_ENABLE" "FLYLINE_DISABLE"];
      PasswordAuthentication = false;
      AllowUsers = null; # Allows all users by default. Can be [ "user1" "user2" ]
      UseDns = true;
      X11Forwarding = false;
      PermitRootLogin = "prohibit-password"; # "yes", "without-password", "prohibit-password", "forced-commands-only", "no"
    };
  };
}
