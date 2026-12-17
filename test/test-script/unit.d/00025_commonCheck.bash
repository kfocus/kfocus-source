# Copyright 2019-2026 MindShare Inc.
# Unit test written for the Kubuntu Focus by
#   Michael Mikowski, Erich Eickmeyer, Aaron Rainbolt
#
# 00025_commonCheck.bash: Test common.2.source lib functions
#
# This code is designed to be sourced and run by
#   the test harness, runUnitTests.
#   DO NOT run directly as thate may imperil the host system.
#
# + All _t00-prefixed variables are from _runUnitTests.
# + All _cm2-prefixed variables are from common.2.source
# + All package for used to override a test package should be clearly noted.
# + See other tests for example use of the Expect files.
#
# set -u is applied in _runUnitTests

## BEGIN Scrub beginning and trailing whitespace
# Works like sed 's/^\s\+//' <<< "$*" | sed 's/\s\+//';
_echoScrubStrFn () { xargs <<< "$*"; }
_echoFormatFn   () { printf '  %-4.4s : %-14.14s %-2.2s %-14.14s ' "$@"; }
## . END Scrub beginning and trailing whitespace

# Common symbols and functions for kfocus bash scripts
# Can be used with scripts that use set -u and set -e
#
# STRINGS AND LISTS
#   _cm2Arg01 (arg1)  : First  argument (DEPRECATED)
#   _cm2Arg02 (arg2)  : Second argument (DEPRECATED)
#
#   _cm2ModelCode     : Cached model code for system like 'm2g6'
#   _cm2ModelLine     : Matching ModelTable line like 'm2g6|m2g6|M2 GEN 6|...'
#   _cm2ModelHeadList : Header fields like [ code config_code label ... ]
#   _cm2ModelTable    : Table of supported models
#
#   _cm2KdiagExe      : Kdialog command string; '' if not found
#   _cm2IsTty         : 'y' or 'n' if this is a tty session
#
#   _cm2BlockMsg      : Message for _cm2ErrFn, _cm2SucFn, and _cm2WarnFn
#   _cm2CliType       : cli type, (cli|whiptail)
#   _cm2DmiProductNameFile : DMI Product name file
#   _cm2DmiProductSkuFile  : DMI SKU file
#
#   _cm2HtmBeginStr   : <html><body>
#   _cm2HtmEndStr     : </body></html>
#   _cm2HtmH3Str      : <h3 ...>
#   _cm2HtmPStr       : <p ...>

#   _cm2LogExe        : Logger command; '' if not found
#   _cm2LogLevelIdx   : Current log level (5 is default, see syslog)
#   _cm2LogLevelName  : Current log name  (5 = notice,   see syslog)
#   _cm2LogTag        : Current log prefix, e.g. 'kfocus-pick-gcc'
#   _cm2PlasmaScriptDir : KFocus Plasma scripts dir
#   _cm2DbusSendExe   : Command for dbus-send; '' if not found
#   _cm2RmExe         : File rm command, '/bin/rm';
#   _cm2WhiptailExe   : Whiptail command, '' if not found
#
# KEY
#   <key>[_][A] <methodName> : <description>
#   key            = key for test
#   [_]            = if present, see the key below for additional docs
#   [A]            = if present, see the key below for Tests
#   <methodName>   = Name of method
#   <description>  = Short description of method
#
# METHODS
#   00   _cm2EchoFn      : Echo -e input string to STDERR
#   01   _cm2NechoFn     : Echo -ne input string to STDERR
#   02   _cm2EchoIntFn   : Convert and echo integer
#   03   _cm2SetMsgFn    : Set _cm2BlockMsg variable
#                        : stderr "== BEGIN : $_cm2BlockMsg"
#   04a  _cm2ErrStrFn    : stderr "error: $input_str"
#   04_  _cm2ErrFn       : stderr "== . END : FAIL $_cm2BlockMsg"
#   05_  _cm2SucFn       : stderr "== . END : OK   $_cm2BlockMsg"
#   06_  _cm2WarnFn      : stderr "== . END : WARN Could not $_cm2BlockMsg"
#   07   _cm2SucStrFn    : stderr "ok  : $input_str"
#   08   _cm2WarnStrFn   : stderr "warn: $input_str"
#
#   09   _cm2MkTmpFileFn : Make a tmp file
#   0a   _cm2MkTmpDirFn  : Make a tmp directory
#   0a1  _cm2LsFn        : Cleanly list files with Find
#
#   0b_A _cm2EchoStackFn     : Echo -e call stack
#   0c   _cm2TrapExitFn      : Use as |trap _cm2TrapExitFn            EXIT; |
#   0d   _cm2TrapErrorFn     : Use as |trap '_cm2TrapErrorFn $LINENO' ERR;  |
#   0e   _cm2TrapInterruptFn : Use as |trap _cm2TrapInterruptFn     SIGINT; |
#   0f_  _cm2GetEscExeFn     : Get escalation command
#                            : ('sudo|pkexec' or fail if not possible)
#   0g_  _cm2AskExitFn       : _cm2AskExitFn 0 'Press return to finish'
#   0h_  _cm2InterruptFn     : Use as 'trap _cm2InterruptFn SIGINT SIGTERM'
#                            : (DEPRECATED)
#
#   0i_  _cm2ReadPromptYnFn      : CLI prompt for Yes or No with default
#   0j_  _cm2RunLongCmdFn        : Run sudo command with spinner
#   0k_  _cm2CalcModelCodeFn     : If unset, calc and set _cm2ModelCode
#   0l_  _cm2CalcModelLineFn     : If unset, calc and set _cm2ModelLine
#   0m_  _cm2MakeModelHeadListFn : Creates list column titles from model table header
#   0n_A _cm2EchoModelStrFn      : Echo the ${_search_key} field for host system
#   0o_  _cm2ChkDupRunFn         : Check if another process is running the script
#                                : (deprecated, use flock)
#   0o0_ _cm2ReinstallPkgsFn     : Reinstall packages always, allow downgrades
#   0o1_ _cm2SmartInstallPkgsFn  : Install, reinstall, upgrade pkgs unattended
#   0p_A _cm2ChkInstalledPkgFn   : Quickly check if a package is installed
#   0q_A _cm2ChkPkgFn            : Quickly check if a package is available
#   0r_A _cm2EchoInstalledVersFn : Echo installed version of package
#
#   0s_A _cm2AssignExeVarsFn     : Assign exe vars to qualified, tested paths
#   0t_  _cm2StripTagsFn         : Remove HTML tags from string
#   0t1_ _cm2SetIsTtyFn          : Override and set _cm2IsTty for tests
#   0v_A _cm2PromptUserFn        : Prompt user through GUI or term as available
#   0w_  _cm2EscapeRxCharsFn     : Escape regex chars for use in grep -E '...'
#   0x_A _cm2TestVersFn          : Compare version strings w/dots or dashes
#   0y_A _cm2SetLogTagFn, _cm2SetLogLevel, _cm2LogFn
#
#   10   _cm2CatStripEchoFn         : Cat file with spaces and cr removed
#   11   _cm2SetCliTypeFn           : Set _cm2CliType to 'cli' or 'whiptail'
#   12   _cm2RunPlasmaScriptFn      : Run a plasmashell script
#   13   _cm2EchoGraphicalLoginInfoFn : Echo username and UID for graphical
#                                       logins
#   14   _cm2SudoEnvFn              : Mimic 'sudo -E' by injecting a full
#                                     environment into the command line
#   15_A _cm2EchoPlasmaKbLayoutFn   : Echo Plasma's active keyboard layout

#####
# See CONTRIBUTING.md, Header Section for function doc template
# 04_
## BEGIN _cm2ErrFn {
# Summary   : _cm2ErrFn;
# Purpose   : END block message ($_cm2BlockMsg) with FAIL notice
# Example   : _cm2ErrFn;
# Arguments : none
# Globals   : Package symbol _cm2BlockMsg
# Outputs   : Prints a block end message to STDERR
# Returns   : none
## . END _cm2ErrFn }

# 05_
## BEGIN _cm2SucFn {
# Summary   : _cm2SucFn;
# Purpose   : END block message ($_cm2BlockMsg) with OK notice
# All other details are identical to _cm2ErrFn
## . END _cm2SucFn }

# 06_
## BEGIN _cm2WarnFn {
# Summary   : _cm2WarnFn;
# Purpose   : END block message ($_cm2BlockMsg) with warning notice
#           : All other details are identical to _cm2ErrFn
## . END _cm2WarnFn }

# 0b_A
## BEGIN _cm2EchoStackFn {
# Summary   : _cm2EchoStackFn;
# Purpose   : Echo call stack to STDERR in revers array order
#           :   https://unix.stackexchange.com/questions/412868
# Example   : _cm2EchoStackFn;
# Arguments : none
# Globals   : none
# Outputs   : Prints stack to STDERR
# Returns   : none
# . END _cm2EchoStackFn }
_audit_cm2EchoStackFn () {
  declare _asset_fn_str _expect_str _solve_str;

  _asset_fn_str='_cm2EchoStackFn';
  _expect_str='main 163:_t00MainFn 151:_t00RunTestScriptsFn '
  _expect_str+='98:_runTestFn 525:';
  _solve_str="$("${_asset_fn_str}" 2>&1)";

  # Strip numbers
  # shellcheck disable=SC2001
  _expect_str="$( sed 's/[0-9]\+/xxx/g' <<< "${_expect_str}" )";
  # shellcheck disable=SC2001
  _solve_str="$(  sed 's/[0-9]\+/xxx/g' <<< "${_solve_str}"  )";

  printf '  %-.40s\n' "Assert for ${_asset_fn_str}" >&2;
  if [ "${_solve_str}" = "${_expect_str}" ]; then
    _cm2EchoFn "  ok   : Solved matches expected";
    return 0;
  else
    _cm2EchoFn "  fail : Solved |${_solve_str}|
      !~ expect |${_expect_str}|";
    return 1;
  fi
}

# 0f_
# BEGIN _cm2GetEscExeFn {
# Summary   : _cm2GetEscExeFn
# Purpose   : Get escalation exe string like 'sudo' or 'pkexec'
#           :   based on XDG_SESSION_TYPE which is used to
#           :   set _cm2IsTty. If this is 'y' and we don't have
#           :   sudo rights, return 1. The 'sudo' string is still
#           :   returned as a precaution.
# Example   : _escExe="$(_cm2GetEscExeFn)" || exit;
# Arguments : none
# Globals   : Package symbols _cm2IsTty, _cm2PromptUserFn
# Outputs   : 'sudo' or 'pkexec' to STDOUT
#           : User prompt in tty mode uses STDERR
# Returns   : 0 on success, 1 if the user does not have sudo right.
## . END _cm2GetEscExeFn }

# 0g_
## BEGIN _cm2AskExitFn {
# Summary   : _cm2AskExitFn <exit_int> <exit_prompt>
# Purpose   : Provide standard means to request exit with value.
# Example   : _cm2AskExitFn 0 'Process is complete. Press return to exit.';
# Arguments : $1 = exit integer. $2 = exit_prompt or '' for default.
# Globals   : Package symbols _cm2NechoFn, _cm2EchoFn
# Outputs   : Prompt is presented in STDERR, input is STDIN
# Returns   : 'exit' with the provided integer
## . END _cm2AskExitFn }

# 0h_
## BEGIN _cm2InterruptFn {
# Summary   : _cm2InterruptFn; # DEPRECATED
# Purpose   : Provides an option to quit script
# Example   : _cm2InterruptFn;
# Arguments : none
# Globals   : Package symbols _cm2EchoFn, _cm2ReadPromptYnFn
# Outputs   : Prompts to STDERR, input is STDIN
# Returns   : 98 if the user approved the exit
## . END _cm2InterruptFn }

# 0i_
## BEGIN _cm2ReadPromptYnFn {
# Summary   : _cm2ReadPromptYnFn <_prompt_str> <default_ans_str(y/n)>
# Purpose   : Prompt a user to answer yes or no with default preference
# Example   : _ans_str="$( _cm2ReadPromptYnFn 'Shall we proceed' 'y' )";
# Arguments : $1 = _prompt_str $2 = _default_answer_str
# Globals   : none
# Outputs   : Prompt is STDERR. Response is STDOUT.
# Returns   : none
## . END _cm2ReadPromptYnFn }

# 0j_
## BEGIN _cm2RunLongCmdFn {
# Summary   : _cm2RunLongCmdFn [AS_USER] <_prompt_msg> <_command>
#             [ <arg1>, ... ]
# Purpose   : Run command with spinner in GUI or TTY
# Example   : _cm2RunLongCmdFn 'Install packages' 'apt' 'install' "${list[@]}";
# Arguments : $1 = _prompt_msg, $2 = _command, $3... command arguments
#    By default, commands run as root via sudo or pkexec. The special string
#    'AS_USER' can be placed before all other arguments to run the command as
#    a standard user.
# Globals   : Package symbols _cm2IsTty, _cm2RmExe, _cm2MkTmpFileFn
# Outputs   : Prompt to STDERR or GUI. Command STDOUT is echoed to STDOUT
# Returns   : Command return value
## . END _cm2RunLongCmdFn }

# 0k_
## BEGIN _cm2CalcModelCodeFn {
# Summary   : _cm2CalcModelCode [ <_do_quiet_flag> ];
# Purpose   : Calc system model code and set _cm2ModelCode
# Example   : _cm2CalcModelCode y;
# Arguments : $1 = _do_quiet_flag
# Globals   : Package symbols _cm2ModelCode, _cm2DmiProductNameFile, _cm2DmiProductSkuFile
# Outputs   : Echo _cm2ModelCode to STDOUT unless _do_quiet_flag provided
# Returns   : none
## . END _cm2CalcModelCodeFn }

# 0l_
## BEGIN _cm2CalcModelLineFn {
# Summary   : _cm2CalcModelLineFn [ <_do_quiet_flag> ];
# Purpose   : Set _cm2ModelLine if needed
# Example   : _cm2CalcModelLineFn 'y'
# Arguments : $1 = _do_quiet_flag
# Globals   : Package symbols _cm2ModelLine, _cm2ModelCode, _cm2ModelTable
# Outputs   : Echo _cm2ModelLine to STDOUT unless _do_quiet_flag provided
# Returns   : none
## . END _cm2CalcModelLineFn }

# 0m_
## BEGIN _cm2MakeModelHeadListFn {
# Summary   : _cm2MakeModelHeadListFn
# Purpose   : Creates list column titles from model table header
# Example   : _cm2MakeModelHeadListFn
# Arguments : none
# Globals   : Package symbols _cm2ModelTable _cm2ModelHeadList
# Outputs   : <list stderr, stdout>
# Returns   : <specify return values or none>
## . END _cm2MakeModelHeadListFn }

# 0n_A
## BEGIN _cm2EchoModelStrFn {
# Summary   : _cm2EchoModelStrFn <_search_key>
# Purpose   : Echo the ${_search_key} field for host system
# Example   : _cm2EchoModelStrFn 'is_nv_sys'
# Arguments : $1 = field_key
#           : See header in _cm2ModelTable for a list of fields.
# Globals   : Package symbols _cm2ModelHeadList, _cm2ModelLine,
#           :   _cm2MakeModelHeadListFn, _cm2CalcModelLineFn,
#           :   _cm2WarnStrFn
# Outputs   : Echos requested column to STDOUT (or blank if missing)
#           : Echos errors to STDERR
# Returns   : none
## . END _cm2EchoModelStrFn }
#
## BEGIN _audit_cm2EchoModelStrFn {
_audit_cm2EchoModelStrFn () {
  # bashsupport disable=BP2001
  declare _assert_table _assert_count _assert_idx _fail_count \
    _loop_line _col_idx _col_key _did_assert_fail _bit_list _name_str \
    _expect_str _calc_str _restore_name_file _restore_sku_file;

  _restore_name_file="${_cm2DmiProductNameFile:-}";
  _restore_sku_file="${_cm2DmiProductSkuFile:-}";
  _assert_table=(
    # dmi_code|model_name|is_nvidia|config_code|sku_code
    'PD5x_7xPNP_PNN_PNT|m2g4|y|m2g4'
    'PC5x_7xHP_HR_HS|m2g3|y|default'
    'PC5|m2g2|y|default'
    'PCX0DX|m2g1|y|default'
    'P95_96_97Ex,Rx|m1g1|y|default'
    'NV4XMB,ME,MZ|xeg1|n|generic'
    'PD 5x_ 7xPNP_ PNN_ PNT\n|m2g4|y|m2g4'
    'NV4XMB, ME, MZ\n|xeg1|n|generic'

    'NUC11PAHi7|nxg1|n|nxg1'
    'NUC11PAHi5|nxg1|n|nxg1'
    'nuc11pah i5|nxg1|n|nxg1'
    'NUC12WSHi22|nxg2|n|nxg1'
    'NUC12WSHi|nxg2|n|nxg1'
    'NUC12WSH-B3|nxg2|n|nxg1'
    'NUC12WSH-B|nxg2|n|nxg1'

    # All Iridium systems use an SKU for identification
    'iridium|ir14g1|n|ir14g1|LCS14-12i12345'
    'iridium|ir14g2|n|ir1Xg2|LCS14-13i'
    'iridium|ir16g2|n|ir1Xg2|LCS16-13i'
    'iridium|ir14g3|n|ir1Xg3|LCS14-15u'
  );

  # Mock dmi files
  # bashsupport disable=BP2001
  _cm2DmiProductNameFile="${_t00RunDir}/model_file";
  # bashsupport disable=BP2001
  _cm2DmiProductSkuFile="${_t00RunDir}/sku_file";
  mkdir -p "${_t00RunDir}";
  _assert_count="${#_assert_table[@]}";
  _assert_idx=0;
  _fail_count=0;

  for _loop_line in "${_assert_table[@]}"; do
    _did_assert_fail='n';

    # Read information
    IFS='|' read -r -a _bit_list <<< "${_loop_line}";

   # Mock model change
    # bashsupport disable=BP2001
    _cm2ModelCode='';
    # bashsupport disable=BP2001
    _cm2ModelLine='';
    _name_str="${_bit_list[0]}";
    echo "${_name_str}" > "${_cm2DmiProductNameFile}";
    echo "${_bit_list[4]:-}" > "${_cm2DmiProductSkuFile}";

    # Compare
    {  printf '  %-40.40s' "Assert for ${_name_str} ";
       printf '%02i / %02i \n' "${_assert_idx}" "${_assert_count}"
    } >&2

    _col_idx=1;
    for _col_key in code is_nv_sys config_code; do
      _expect_str="${_bit_list[${_col_idx}]}";
      _calc_str="$(_cm2EchoModelStrFn "${_col_key}")";
      if [ "${_expect_str}" = "${_calc_str}"  ]; then
        printf '  ok   : Col key | %-12.12s | matches | %-12.12s |\n' \
          "${_col_key}" "${_expect_str}" >&2;
      else
        printf '  fail : Col key | %-12.12s | NOMATCH | %-12.12s |\n' \
          "${_col_key}" "${_expect_str}" >&2;
        _cm2EchoFn "    Found string is |${_calc_str}|";
        _did_assert_fail='y';
      fi
      (( _col_idx++ ));
    done

    if [ "${_bit_list[1]}" = "$(_cm2CalcModelCodeFn)" ]; then
      _cm2EchoFn "  ok   : Code matches |${_expect_str}|";
    else
      _cm2EchoFn "  fail : Code nomatch |${_expect_str}|";
      _did_assert_fail='y';
    fi

    if [ "${_did_assert_fail}" = 'y' ]; then
      (( _fail_count++ ));
    fi
    (( _assert_idx++ ));
  done;
  _cm2DmiProductNameFile="${_restore_name_file}";
  _cm2DmiProductSkuFile="${_restore_sku_file}";
  return "${_fail_count}";
}
## . END _audit_cm2EchoModelStrFn }

# 0o_
## BEGIN _cm2ChkDupRunFn {
# Summary   : _cm2ChkDupRunFn [ <_basename>]; # DEPRECATED, use lock file
# Purpose   : Check if another process is running the script
#           :   https://stackoverflow.com/questions/16807876
# Example   : _dupStr="$(_cm2ChkDupRunFn)";
# Arguments : $1 = basename (optional)
# Globals   : $0
# Outputs   : Echo to STDOUT pid of offending processes or blank string
# Returns   : none
# WARNING   : Only use this if exe name is unique. Otherwise, false
#   positives can occur. If you must absolutely ensure there is no dup
#   process, create a lock file (see "flock" in kfocus-pstate).
## . END _cm2ChkDupRunFn }

# 0o0_
## BEGIN _cm2ReinstallPkgsFn {
# Summary   : _cm2ReinstallPkgsFn <package-list>
# Purpose   : Reinstall all packages listed, always.
#   Retain configuration files only if changed.
## . END _cm2ReinstallPkgsFn }

# 0o1_
## BEGIN _cm2SmartInstallPkgsFn {
# Summary   : _cm2SmartInstallPkgsFn <package-list>
# Purpose   : Install, reinstall, upgrade, downgrade unattended.
#   For each package in <package-list>:
#     * SAME: Install if not currently installed, mark manual
#     * SAME: If installed, only reinstall IFF there is an upgrade
#             or downgrade available.
#     * SAME: Will remove broken dependency packages if required
#     * SAME: Work with downgrades forced by pinning.
#     * SAME: Pull in changed dependencies and recommends.
#     * BETTER: Keep any (auto|manual) mark on upgrades; install always
#       sets manual.
#     * SAME: Leaves any config file as-is IFF it has changed,
#       otherwise it updates it.
#       (This is the same as install with the options of
#        Dpkg::Options of --force-confdef and --force-confold.)
#     * SAME: Does not attempt interactive control
#         (same as install with the 'noninteractive' setting)
# Example   : _cm2SmartInstallPkgsFn dkms
# Arguments : "${@}" - list of package to install or upgrade
# Globals   : DEBIAN_FRONTEND
# Outputs   : Normal apt-get minimal output
# Returns   : The result of apt-get call
## . END _cm2SmartInstallPkgsFn }

# 0p_A
## BEGIN _cm2ChkInstalledPkgFn {
# Summary   : _cm2ChkInstalledPkgFn <_pkg_name>;
# Purpose   : Quickly check if a package is installed
# Example   : _cm2ChkInstalledPkgFn kfocus-nvidia;
# Arguments : $1 = _pkg_name
# Globals   : none
# Outputs   : none
# Returns   : 0 = package installed; >0 = not installed
## . END _cm2ChkInstalledPkgFn }
#
## BEGIN _audit_cm2ChkInstalledPkgFn {
_audit_cm2ChkInstalledPkgFn () {
  declare _ret_int _skip_count _loop_pkg_name ;
  _ret_int=0;
  _skip_count=0
  for _loop_pkg_name in $(apt list --installed |grep -v Listing |sed 's|/.*$||g'); do
    (( _skip_count++ ));
    if (( _skip_count < 25 )); then
      # _cm2EchoFn "${_skip_count} SKIPPING ${_loop_pkg_name}";
      continue;
    fi
    # _cm2EchoFn "Processing ${_loop_pkg_name}";
    _skip_count=0;
    printf '  %-40.40s' "Assert for ${_loop_pkg_name}" >&2;
    if _cm2ChkInstalledPkgFn "${_loop_pkg_name}"; then
      _cm2EchoFn "  ok   : Found pkg";
    else
      _cm2EchoFn "  fail : Not found";
      _ret_int=1;
    fi
  done

  for _loop_pkg_name in fake-package-name to-not-be-found; do
    printf '  %-40.40s' "Assert for ${_loop_pkg_name}" >&2;
    if _cm2ChkInstalledPkgFn "${_loop_pkg_name}"; then
      _cm2EchoFn "  fail : found";
      _ret_int=1;
    else
      _cm2EchoFn "  ok   : Not found";
    fi
  done

  return "${_ret_int}";
}
## . END _audit_cm2ChkInstalledPkgFn }

# 0q_A
## BEGIN _cm2ChkPkgFn {
# Summary   : _cm2ChkPkgFn <_pkg_str>;
# Purpose   : Quickly check if a package is available
# Example   : _cm2ChkPkgFn kfocus-nvidia;
# Arguments : $1 = _pkg_str
# Globals   : Requires apt-cache command
# Outputs   : none
# Returns   : 0 = package available; >0 = not available
## . END _cm2ChkPkgFn }
#
# 0r_A
## BEGIN _cm2EchoInstalledVersFn {
# Summary   : _cm2EchoInstalledVersFn <_pkg_name>
# Purpose   : Echo installed version of package
# Example   : _cm2EchoInstalledVersFn kfocus-settings
# Arguments : $1 = _pkg_name
# Globals   : Requires dpkg-query command
# Outputs   : Echos version string or blank to STDOUT
# Returns   : none
## . END _cm2EchoInstalledVersFn }
#
## BEGIN _audit_cm2ChkPkgFn {
_audit_cm2ChkPkgFn () {
  declare _assert_table _ret_int _loop_line _bit_list _arg_list \
    _chk_int _vers_expect_list _vers_expect_idx \
    _vers_loop_pkg _vers_str _vers_expect_int;
  _assert_table=(
    # _pkg_list, _find_expect, _vers_expect_list, descr
    'kfocus-main|0|0|Single package match'
    'fake-package-name|1|1|Fake Package, no match'
    'konsole|0|0|Single package match'
    'konsole-|0|0|Package with a trailing "-" is ignored'
    'kfocus-m|1|1|Partials are not be supported'
    'linux-image|1|1|No package only called linux-image'
    'kfocus-main kfocus-hw|0|0 0|Valid pkg list'
    'konsole- kfocus-main kfocus-hw|0|0 0|List with remove suffix1'
    'kfocus-main konsole- kfocus-hw|0|0 0|List with remove suffix2'
    'kfocus-main kfocus-hw konsole-|0|0 0|List with remove suffix3'
    'kfocus-main kfocus-hw fake-package-name|1|0 0 1|Bad package in list'
  );
  _ret_int=0;

  for _loop_line in "${_assert_table[@]}"; do
    IFS='|' read -r -a _bit_list <<< "${_loop_line}";
    printf '  %-40.40s' "Assert for ${_bit_list[0]}" >&2;

    # This call allows for list of packages
    read -r -a _arg_list <<< "${_bit_list[0]}";
    _cm2ChkPkgFn "${_arg_list[@]}";
    _chk_int="$?";

    if [ "${_chk_int}" = "${_bit_list[1]}" ]; then
      _cm2EchoFn "  ok   : pkg find match";
    else
      _cm2EchoFn "  fail : ${_chk_int} != ${_bit_list[1]}";
      _ret_int=1;
    fi

    # This loop checks versions for packages; packages that are marked for
    # removal are skipped. Expected return values are in bit_list[2].
    read -r -a _vers_expect_list <<< "${_bit_list[2]}";
    _vers_expect_idx=0;
    for _vers_loop_pkg in "${_arg_list[@]}"; do
      # Skip pkg marked for removal
      if [[ "${_vers_loop_pkg}" =~ ^.*-$ ]]; then continue; fi

      # Announce assert
      _vers_str="$(_cm2EchoInstalledVersFn "${_vers_loop_pkg}")";
      printf '  %-40.40s' "  Version ${_vers_loop_pkg} v${_vers_str}" >&2;

      _chk_int=0;
      if [ -z "${_vers_str}" ]; then _chk_int=1; fi
      _vers_expect_int="${_vers_expect_list[$_vers_expect_idx]}";
      if (( "${_chk_int}" == "${_vers_expect_int}" ));
        then _cm2EchoFn "  ok   : version check |${_vers_expect_int}|";
      else
        _cm2EchoFn "  fail : version check |${_vers_expect_int}|";
        _ret_int=1;
      fi
      (( _vers_expect_idx++ )) || true;
    done
  done
  return "${_ret_int}";
}
## . END _audit_cm2ChkPkgFn }

# 0s_A
## BEGIN _cm2AssignExeVarsFn {
# Summary   : _cm2AssignExeVarsFn '<name>|<command>[|<type>|<required>', ...
# Purpose   : For all in the arg list, assign value to global variable <name>
#   If <type> = 'exe' (default), value is 'command -v <command>'
#     if found and executable; otherwise ''.
#     Multiple command paths may be supplied, delimited by a comma.
#     This is useful if we want to try alternate paths.
#     The first valid path is used.
#   If <type> = 'filerw', value is <command> filepath if writable.
#   If <type> = 'filero', value is <command> filepath if readable.
#   If <required> = 'required' (default), a return status of 1 is provided
#     if any path lookup fails.
#   If <required> = 'optional', the value is '', and the return value
#     is not affected.
#
# Example   : declare _lspciExe _printfExe;
#           : _cm2AssignExeVarsFn '_lspciExe|lspci' '_printfExe|printf';
# Arguments : One delimited string per variable
# Globals   : Package symbols _cm2WarnStrFn
# Outputs   : Echos warnings and errors to STDERR
# Returns   : 0 if all exes are found and set; 1 otherwise.
## . END _cm2AssignExeVarsFn
#
## BEGIN _audit_cm2AssignExeVarsFn {
_audit_cm2AssignExeVarsFn () {
  declare _assert_table _assert_count _assert_idx _fail_count \
    _loop_line _bit_list _cmd_str _type _req_key _expect_str _expect_int \
    _arg_list _stat_str _err_str _return_int;

  _assert_table=(
    # Command/path     | Type   | Required | R | Expect Value
    'awk               |        |          | 0 |/usr/bin/awk'
    'tr                |        |          | 0 |/usr/bin/tr'
    # Since cmd is not found sets as ''. Ret is 1 because required.
    'snuggle_bear      | exe    |          | 1 |'
    # Since cmd is not found sets as ''. Ret is 1 because required.
    'snuggle_bear      | exe    | required | 1 |'

    # Find the second path, so returns 0.
    'snuggle_bear,/usr/bin/awk   | exe | required | 0 |/usr/bin/awk'
    'pizzaX,pizzaY,/usr/bin/tr   | exe | required | 0 |/usr/bin/tr'
    # No path works, so return 1
    'pizzaX,pizzaY,/usr/bin/XXNO | exe | required | 1 |'

    # Since cmd is not found sets as ''. Ret is 0 because optional.
    'snuggle_bear      | exe    | optional | 0 |'
    'tr                | filero |          | 1 |'
    '/usr/bin/tr       | filero |          | 0 |/usr/bin/tr'
    '/usr/bin/tr       | filerw |          | 1 |'
    '/etc/lsb-release  | filero |          | 0 |/etc/lsb-release'
    '/etc/lsb-release  | filerw |          | 1 |'
    '/etc/lsb-release  | unreal |          | 1 |'
    # Since the file is not rw, sets as ''. Ret is 0 because optional.
    '/etc/lsb-release  | filerw | optional | 0 |'
    # Since the type is not known, this should always return 1
    '/etc/lsb-release  | unreal | optional | 1 |'
  );

  _assert_count="${#_assert_table[@]}";
  _assert_idx=1;
  _fail_count=0;

  { printf '  %-4.4s : %-17.17s|%-8.8s|%-8.8s|%-1.1s|%-17.17s\n' \
    "Stat" "Command/path" "Type" "Required" " " "Expect Value";
  } >&2;
  for _loop_line in "${_assert_table[@]}"; do
    readarray -t -d'|' _bit_list <<< "${_loop_line}";
    _cmd_str="$(    _echoScrubStrFn "${_bit_list[0]}" )";
    _type="$(       _echoScrubStrFn "${_bit_list[1]}" )";
    _req_key="$(    _echoScrubStrFn "${_bit_list[2]}" )";
    _expect_int="$( _echoScrubStrFn "${_bit_list[3]}" )";
    _expect_str="$( _echoScrubStrFn "${_bit_list[4]}" )";

    declare _assert01Str _assert02Str;
    if [ -n "${_type}" ] && [ -n "${_req_key}" ]; then
      _arg_list=(
        "_assert01Str|${_cmd_str}|${_type}|${_req_key}"
        "_assert02Str|${_cmd_str}|${_type}|${_req_key}"
      );
    elif [ -n "${_type}" ]; then
      _arg_list=(
        "_assert01Str|${_cmd_str}|${_type}"
        "_assert02Str|${_cmd_str}|${_type}"
      );
    else
      _arg_list=(
        "_assert01Str|${_cmd_str}"
        "_assert02Str|${_cmd_str}"
      );
    fi

    _cm2AssignExeVarsFn "${_arg_list[@]}" 2> /dev/null;
    _return_int="$?";

    if [ "${_assert01Str}" != "${_assert02Str}" ]; then
      _stat_str='fail';
      _err_str="Consecutive assignments do not match";
    elif [ "${_assert01Str}" = "${_expect_str}" ]; then
      _stat_str='ok';
    else
      _stat_str='fail';
      _err_str="${_assert01Str} != ${_expect_str}";
    fi

    unset _assert01Str _assert02Str;
    if [ "${_return_int}" != "${_expect_int}" ]; then
      _err_str="Unexpected return |${_return_int}| != |${_expect_int}|";
      _stat_str='fail';
    fi

    { printf '  %-4.4s : %-17.17s|%-8.8s|%-8.8s|%-1.1s|%-17.17s|' \
     "${_stat_str}" "${_cmd_str}" "${_type}" "${_req_key}" \
     "${_expect_int}" "${_expect_str}";
     printf '%02i / %02i \n' "${_assert_idx}" "${_assert_count}";
    } >&2

    if [ "${_stat_str}" = 'fail' ]; then
      _cm2EchoFn "    Diagnostics: ${_err_str}";
      (( _fail_count++ ));
    fi
    (( _assert_idx++ ));
  done

  if (( _fail_count > 0 )); then
    _cm2EchoFn "  ${_fail_count} of ${_assert_count} asserts failed.";
  fi
  return "${_fail_count}";
}
## . END _cm2AssignExeVarsFn }

# 0t_
## BEGIN _cm2StripTagsFn {
# Summary   : _cm2StripTagsFn <_arg_string> <_do_strip_last>
# Purpose   : Modify an HTML message for use in the terminal:
#   * Remove leading spaces
#   * Remove any <head>...</head> or <style>...<style> components
#   * Remove any <tag> or </tag> (but retain content)
#   * Convert HTML entities &lt; and &gt; to < and >.
#   * Remove leading and trailing new lines
#   * _do_strip_last options are as follows:
#     y) If more than one line, remove the last line.
#        This is so final lines like 'Press OK to continue'
#        can be removed and replaced line like
#        'Press <return> to continue' when converted to CLI.
#        This is used with the 'p' option in cm2PromptUserFn.
#     w) Leave the string alone (without changes)
#     n) (default) Same as w, except remove trailing '?'
#
# Example   : _cm2StripTagsFn "${_prompt_html}";
# Arguments : $1 = _prompt_html
# Globals   : none
# Outputs   : Echos stripped string to STDOUT
# Returns   : none
## . END _cm2StripTagsFn }

_audit_cm2StripTagsFn () {
  declare _input_multi_str   _expect_multi_w_str        \
    _expect_multi_n_str      _expect_multi_y_str        \
    _input_single_str        _expect_single_w_str       \
    _expect_single_n_str     _expect_single_y_str       \
    _input_multi_noq_str     _expect_multi_noq_w_str    \
    _expect_multi_noq_n_str  _expect_multi_noq_y_str    \
    _input_single_noq_str    _expect_single_noq_w_str   \
    _expect_single_noq_n_str _expect_single_noq_y_str   \
    _assert_table _loop_line _assert_count _assert_idx  \
    _fail_count _bit_list _input_str _cmd_list          \
    _expect_str _parse_key _output_str _stat_str;

  _input_multi_str='<html>
<h1>Resistance Is Futile</h1>
<p style="margin-left:30px">Or is it?<br></p>

<p style="margin-left:30px">Continue now?</p>
</html>
';
  _expect_multi_w_str='Resistance Is Futile
Or is it?

Continue now?';
  _expect_multi_n_str="$(sed '$ s|\?\s*$||g' <<< "${_expect_multi_w_str}")";
  _expect_multi_y_str="$(head -n-1 <<< "${_expect_multi_w_str}")";

  _input_single_str='<p class="brute" style="foo">Shall we continue?</p>';
  _expect_single_w_str='Shall we continue?';
  _expect_single_y_str="${_expect_single_w_str}";
  _expect_single_n_str='Shall we continue';

  _input_multi_noq_str='<html>
<h1>Join the Boating Party</h1>

<p style="margin-left:30px">Do not underestimate
all the fun?<br></p>

<p>Bring a friend? Or a buddy!</p>

<p style="margin-left:30px">Press OK to continue.</p>
</html>
';
  _expect_multi_noq_w_str='Join the Boating Party

Do not underestimate
all the fun?

Bring a friend? Or a buddy!

Press OK to continue.';
  _expect_multi_noq_n_str="${_expect_multi_noq_w_str}";
  _expect_multi_noq_y_str="$(head -n-1 <<<"${_expect_multi_noq_w_str}")";

  _input_single_noq_str='<p class="fred">Press OK to continue</p>';
  _expect_single_noq_w_str='Press OK to continue';
  _expect_single_noq_n_str="${_expect_single_noq_w_str}";
  _expect_single_noq_y_str="${_expect_single_noq_w_str}";

  _assert_table=(
    "${_input_multi_str}|${_expect_multi_w_str}|w"
    "${_input_multi_str}|${_expect_multi_n_str}|n"
    "${_input_multi_str}|${_expect_multi_y_str}|y"
    "${_input_multi_str}|${_expect_multi_n_str}"

    "${_input_single_str}|${_expect_single_w_str}|w"
    "${_input_single_str}|${_expect_single_n_str}|n"
    "${_input_single_str}|${_expect_single_y_str}|y"
    "${_input_single_str}|${_expect_single_n_str}"

    "${_input_multi_noq_str}|${_expect_multi_noq_w_str}|w"
    "${_input_multi_noq_str}|${_expect_multi_noq_n_str}|n"
    "${_input_multi_noq_str}|${_expect_multi_noq_y_str}|y"
    "${_input_multi_noq_str}|${_expect_multi_noq_n_str}|"

    "${_input_single_noq_str}|${_expect_single_noq_w_str}|w"
    "${_input_single_noq_str}|${_expect_single_noq_n_str}|n"
    "${_input_single_noq_str}|${_expect_single_noq_y_str}|y"
    "${_input_single_noq_str}|${_expect_single_noq_n_str}"
  );

  _assert_count="${#_assert_table[@]}";
  _assert_idx=1;
  _fail_count=0;
  for _loop_line in "${_assert_table[@]}"; do
    readarray -td '|' _bit_list < <( echo -n "${_loop_line}" );
    _input_str="${_bit_list[0]}";
    _expect_str="${_bit_list[1]}";
    _cmd_list=('_cm2StripTagsFn' "${_input_str}");
    _parse_key="${_bit_list[2]:-}";
    if [ -n "${_parse_key}" ]; then _cmd_list+=("${_parse_key}"); fi
    _output_str="$("${_cmd_list[@]}")";

    if [ "${_output_str}" = "${_expect_str}" ]; then
      _stat_str='ok'; else _stat_str='fail';
    fi
    {  printf '  %-4.4s : %-.02s %-23.23s %-2.2s %-23.23s %02i / %02i \n' \
      "${_stat_str}" "${_parse_key:- }" \
      "${_output_str}" '==' "${_expect_str}" \
      "${_assert_idx}" "${_assert_count}";
    } >&2

    if [ "${_stat_str}" = 'fail' ]; then (( _fail_count++ )); fi
    (( _assert_idx++ ));
  done

  if (( _fail_count > 0 )); then
    _cm2EchoFn "  ${_fail_count} of ${_assert_count} asserts failed.";
  fi
  return "${_fail_count}";
}

# 0v_A
## BEGIN _cm2PromptUserFn {
# Summary   : _cm2PromptUserFn [ -i <_icon_key> ] \
#           :   <_msg> <_win_title> <_query_type>;
# Purpose   : Present a prompt to the user using a kdialog box if available,
#           : OR via STDERR if in a terminal.
# Arguments : $1 = Message string, $2 = Full Window Title, $3 = Query type
#           :   'a' yesno prompt; default answer is 'y'
#           :   'A' yesno prompt; default answer is 'n'
#           :   'w' warningyesno prompt; default and is 'y'
#           :   'p' Simple message box, prompt for return in terminal mode
#           :   '*' Simple message box prompt, no pause in terminal mode
#           : '-i' option for _icon_key
# Globals   : Package symbols _cm2IsTty , _cm2KdiagExe,
#           :   _cm2StripTagsFn, _cm2EchoFn
# Outputs   : In terminal mode, echos prompts to STDERR;
#           :   In GUI mode, opens a kdialog;
#           :   Echos answer to STDOUT for 'a' or 'w' prompts.
# Returns   : none
# TODO      : Document new modes and whiptail functionality
## . END _cm2PromptUserFn }
#
_audit_cm2PromptUserFn () {
  declare _tty_file _assert_table _exit_int _is_tty_save _is_tty _loop_line \
    _bit_list _type_str _prompt_str _ans_str;

  _tty_file="$(tty)";
  _assert_table=( 'a|y' 'a|n' 'A|n' 'A|n' 'w|y' 'w|n' 'p|' );
  _exit_int=0;
  # shellcheck disable=SC2154
  _is_tty_save="${_cm2IsTty}";

  for _is_tty in n y; do
    _cm2SetIsTtyFn "${_is_tty}";

    # Important: we redirect printf to STDERR, but then also ensure that
    #   it is shown because it is required for interactive testing.
    if [ "${_is_tty}" = 'n' ]; then
      printf '  %-.72s\n\n' 'Please answer in GUI' 2>"${_tty_file}" >&2;
    else
      printf '  %-.72s\n\n' 'Please answer in the terminal' 2>"${_tty_file}" >&2
    fi

    for _loop_line in "${_assert_table[@]}"; do
      IFS='|' read -r -a _bit_list <<< "${_loop_line}";
      case "${_bit_list[0]}" in
        [aA]) _type_str='YesNo';;
        w) _type_str='Warn';;
        p) _type_str='Msg';
           [ "${_is_tty}" = 'y' ] && _type_str+=' (prompt)';;
        *) _type_str='Msg';;
      esac

      if [ "${_is_tty}" = 'y' ]; then
        _prompt_str="Confirm ${_type_str}. <br>";
      else
        _prompt_str="Confirm the query and title |${_type_str}|. <br>";
      fi
      if [ -n "${_bit_list[1]:-}" ]; then
        if [ "${_bit_list[1]}" = 'y' ]; then
          _prompt_str+="Choose YES if good<br>";
        else
          _prompt_str+="Choose NO  if good<br>";
        fi
      fi
      if [ "${_is_tty}" = 'n' ]; then
        printf '  %-.72s\n' "Assert $(_cm2StripTagsFn "${_prompt_str}")" >&2;
      fi
      _ans_str="$(
        _cm2PromptUserFn "${_prompt_str}" "${_type_str}" "${_bit_list[0]}" 2>"${_tty_file}"
      )";
      if [ "${_ans_str}" = "${_bit_list[1]:-}" ]; then
        _cm2EchoFn '  ok   : pass';
      else
        _cm2EchoFn '  fail : not as expected';
      fi
    done
  done
  _cm2SetIsTtyFn "${_is_tty_save}";
}

# 0w_
## BEGIN _cm2EscapeRxCharsFn {
# Summary   : _cm2EscapeRxCharsFn <_str>
# Purpose   : Escape regex special chars for use in grep -E '...'
#           :   https://unix.stackexchange.com/questions/20804
# Example   : _cm2EscapeRxCharsFn '[Escape\ Me]$';
# Arguments : $1 = _str
# Globals   : none
# Outputs   : Echo modified string to STDOUT
# Returns   : none
## . END _cm2EscapeRxCharsFn }

# 0x_A
## BEGIN _cm2TestVersFn {
# Summary   : _cm2TestVersFn <_v1> <_v2>
# Purpose   : Compare two version numbers.
#           :   https://stackoverflow.com/questions/4041210
#           :   https://stackoverflow.com/a/37939589/135116
# Example   : _cm2TestVersFn '1.2.10' '1.2.3' # true
# Arguments : $1 = _v1, $2 = _v2
# Globals   : none
# Outputs   : none
# Returns   : 0 if version 1 is greater than version 2; 1 otherwise.
## . END _cm2TestVersFn }
#
## BEGIN _audit_cm2TestVersFn {
_audit_cm2TestVersFn () {
  declare _assert_table _loop_line _assert_count _assert_idx _fail_count \
    _bit_list _v1_str _v2_str _chk_str _stat_str _op_str;

  _assert_table=(
   '     2.5.10 |      2.5.10 |  false'
   '     2.5.6  |      2.5.10 |  false'
   '     1.5.11 |      2.5.10 |  false'
   '     2.5.11 |      2.5.10 |  true'
   '     3.4.8  |      2.5.10 |  true'
   '   1.2.1-10 |    1.2.1-3  |  true'
   '   1.2.1-3  |    1.2.1-10 |  false'
   '     0.1.1  |     0.11.1  |  false'
   '    0.11.1  |      0.1.2  |  true'
   '     1.0.0  |      1.1.1  |  false'
   '     1.9.0  |     1.89.0  |  false'
   '    1.90.0  |     1.89.0  |  true'
   '    1.90.0  |     1.89.2  |  true'
   ' 89-89.1.1  |  90-90.1.1  |  false'
   ' 90-90.1.1  |  89-90.1.3  |  true'
   '01-01-01.02 |    1-1-1.1  |  true'
   '01.01.01.02 |    1.1.1.1  |  true'
   '   1.5.1.1  | 01.06.01.02 |  false'
   '01.06.01.02 |    1.5.1.1  |  true'
   '01-04-01.02 |    1.5.1.1  |  false'
   '   1-4-1.2  |    1.5-1-1  |  false'
   '01-04-01-02 |    1-4-1-1  |  true'
  );

  _assert_count="${#_assert_table[@]}";
  _assert_idx=1;
  _fail_count=0;
  for _loop_line in "${_assert_table[@]}"; do
    IFS='|' read -r -a _bit_list <<< "${_loop_line}";
    _v1_str="$( _echoScrubStrFn "${_bit_list[0]}")";
    _v2_str="$( _echoScrubStrFn "${_bit_list[1]}")";
    _chk_str="$(_echoScrubStrFn "${_bit_list[2]}")";

    if [ "${_chk_str}" = 'true' ]; then
      _op_str='>';
      if _cm2TestVersFn "${_v1_str}" "${_v2_str}"; then
        _stat_str='ok'; else _stat_str='fail';
      fi
    else
      _op_str='<=';
      if _cm2TestVersFn "${_v1_str}" "${_v2_str}"; then
        _stat_str='fail'; else _stat_str='ok';
      fi
    fi
    {  _echoFormatFn "${_stat_str}" "${_v1_str}" "${_op_str}" "${_v2_str}";
       printf '%02i / %02i \n' "${_assert_idx}" "${_assert_count}";
    } >&2

    if [ "${_stat_str}" = 'fail' ]; then (( _fail_count++ )); fi
    (( _assert_idx++ ));
  done

  if (( _fail_count > 0 )); then
    _cm2EchoFn "  ${_fail_count} of ${_assert_count} asserts failed.";
  fi
  return "${_fail_count}";
}
## . END _audit_cm2TestVersFn }

# 0y_A _cm2SetLogTagFn, _cm2SetLogLevel, _cm2LogFn
# Summary   : _cm2SetLogTagFn <tag_str>
# Purpose   : Set a prefix for log messages sent to syslog. Must be set.
# Example   : _cm2SetLogTagFn "${_baseName}";
# Arguments : tag_str (required)
# Globals   : _cm2LogTag is set to value provided
# Outputs   : none
# Returns   : 0 success, 1 failure

# Summary   : _cm2SetLogLevelFn <priority_key>
# Purpose   : Set the low-pass filter for logging, _cm2LogLevelIdx.
# Example   : _cm2SetLogLevelFn 'notice';
# Arguments : priority_key
# Globals   : _cm2LogLevelIdx is set to value from _cm2LogIdxMap
# Outputs   : none
# Returns   : 0 success, 1 failure

# Summary   : _cm2LogFn <priority_key> <message>
# Purpose   : Log to syslog with priority and message. Also echo to STDERR.
#             Lower priority messages with an index value < _cm2LogLevelIdx
#             are not logged.
# Example   : _cm2LogFn 'notice' 'This is a somewhat important message';
# Arguments : priority_key, message
# Globals   : _cm2LogLevelIdx, _cm2LogPriorityMap, _cm2LogIdxMap
# Outputs   : none
# Returns   : 0 success, 1 failure

declare _cm2LogLevelIdx _cm2LogTag; # Hack to get around shellcheck
## BEGIN _audit_cm2SyslogFn {
_audit_cm2SyslogFn () {
  declare _assert_table _loop_line _assert_count _assert_idx _fail_count \
    _bit_list _cmd_str _a1_str _a2_str _a3_str _stat_str \
    _calc_str _expect_str;

  _assert_table=(
   ' log   |   debug | verbose    |DNR'
   ' log   |  notice | masses     |DNR'
   ' log   |    warn | cautious   |DNR'
   ' log   |     err | unexpected |DNR'
   ' log   |    crit | The worst  |DNR'
   ' sett  | AA      | AA[X]'
   ' level | debug   | 7'
   ' log   |   debug | verbose    |AA[X] - DEBUG: verbose '
   ' log   |  notice | masses     |AA[X] - NOTICE: masses '
   ' log   |    warn | cautious   |AA[X] - WARN: cautious '
   ' log   |     err | unexpected |AA[X] - ERR: unexpected'
   ' log   |    crit | The worst  |AA[X] - CRIT: The worst'
   ' level | warn    | 4'
   ' log   |   debug | verbose    |'
   ' log   |  notice | masses     |'
   ' log   |    warn | cautious   |AA[X] - WARN: cautious '
   ' log   |     err | unexpected |AA[X] - ERR: unexpected'
   ' log   |    crit | The worst  |AA[X] - CRIT: The worst'
   ' level | err     | 3'
   ' sett  | BB      | BB[X]'
   ' log   |   debug | verbose    |'
   ' log   |  notice | masses     |'
   ' log   |    warn | cautious   |'
   ' log   |     err | unexpected |BB[X] - ERR: unexpected'
   ' log   |    crit | The worst  |BB[X] - CRIT: The worst'
  );
  _assert_count="${#_assert_table[@]}";
  _assert_idx=1;
  _fail_count=0;

  # Mock logger
  # shellcheck disable=SC2317
  logger () { true; }
  for _loop_line in "${_assert_table[@]}"; do
    IFS='|' read -r -a _bit_list <<< "${_loop_line}";
    _cmd_str="$( _echoScrubStrFn "${_bit_list[0]}")";
    _a1_str="$( _echoScrubStrFn "${_bit_list[1]}")";
    _a2_str="$(_echoScrubStrFn "${_bit_list[2]:-}")";
    _a3_str="$(_echoScrubStrFn "${_bit_list[3]:-}")";

    case "${_cmd_str}" in
      log)
        _expect_str="${_a3_str}";
        if _calc_str="$(_cm2LogFn "${_a1_str}" "${_a2_str}" 2>&1)"; then
          # shellcheck disable=SC2001
          _calc_str="$(sed 's/[0-9]\+/X/g' <<< "${_calc_str}")";
        else
          _calc_str="DNR";
        fi
        ;;
      level)
        if _cm2SetLogLevelFn "${_a1_str}"; then
          _calc_str="${_cm2LogLevelIdx}";
          _expect_str="${_a2_str}";
        fi
        ;;
      sett)
        if _cm2SetLogTagFn "${_a1_str}"; then
          # shellcheck disable=SC2001
          _calc_str="$(sed 's/[0-9]\+/X/g' <<< "${_cm2LogTag}")";
          _expect_str="${_a2_str}";
        else
          # shellcheck disable=SC2001
          _calc_str="$(sed 's/[0-9]\+/X/g' <<< "${_cm2LogTag}")";
          _expect_str="${_calc_str}";
        fi
        ;;
      *)
        _cmd_str='Bad';
        _calc_str='Bad command:';
        _expect_str="${_cmd_str}";
        ;;
    esac

    _stat_str='fail';
    [ "${_calc_str}" = "${_expect_str}" ] && _stat_str='ok';

    {  printf '  %-4.4s : %-6.6s %-30.30s %-30.30s ' \
      "${_stat_str}" "${_cmd_str}" "${_calc_str}" "${_expect_str}";
       printf '%02i / %02i \n' "${_assert_idx}" "${_assert_count}";
    } >&2

    if [ "${_stat_str}" = 'fail' ]; then (( _fail_count++ )); fi
    (( _assert_idx++ ));
  done

  if (( _fail_count > 0 )); then
    _cm2EchoFn "  ${_fail_count} of ${_assert_count} asserts failed.";
  fi
  return "${_fail_count}";
}
## . END _audit_cm2SyslogFn }

## BEGIN _cm2EchoPlasmaKbLayoutFn {
# Summary   : _cm2EchoPlasmaKbLayoutFn
# Purpose   : Gets the active primary keyboard layout from KDE and echoes it.
#           : Does not print layout variations.
# Arguments : none
# Outputs   : Keyboard layout
# Returns   : 0 on success, 1 on failure, 2 if the detected layout is invalid
#           : and the function should be retried.
#
## . END _cm2EchoPlasmaKbLayoutFn }
#
## BEGIN _audit_cm2EchoPlasmaKbLayoutFn {
_kbLayoutIdx='0';
export _kbLayoutIdx;
_audit_cm2EchoPlasmaKbLayoutFn () {
  declare _orig_dbus_send_exe _assert_table _bit_list _loop_line \
    _mode_str _expect_exit_code _expect_output _test_exit_code _test_output \
    _ret_int _msg;

  _orig_dbus_send_exe="${_cm2DbusSendExe}";

  _mock_dbus_send_fn() {
    declare _mode_str _arg _arg_arr_layout_list _arg_arr_layout_idx _arg_arr_list \
      _arg_arr_ref _arg_arr_list_idx _arg_idx _output_map _output_info_str \
      _bit_list;

    _mode_str="${1:-}";
    shift;
    [ -n "${_mode_str}" ] || return 2;

    # Create lists of expected arguments
    _arg_arr_layout_list=(
      --print-reply --session --dest=org.kde.keyboard /Layouts
      org.kde.KeyboardLayouts.getLayoutsList
    );
    _arg_arr_layout_idx=(
      --print-reply=literal --session --dest=org.kde.keyboard /Layouts
      org.kde.KeyboardLayouts.getLayout
    );
    _arg_arr_list=( '_arg_arr_layout_list' '_arg_arr_layout_idx' );
    _output_map=(
      '_arg_arr_layout_list|method return time=1796676521.986502 sender=:1.16 -> destination=:1.237 serial=12074 reply_serial=2
   array [
      struct {
         string "us"
         string ""
         string "English (US)"
      }
      struct {
         string "es"
         string ""
         string "Spanish"
      }
      struct {
         string "de"
         string ""
         string "German"
      }
   ]'
      "_arg_arr_layout_idx|   uint32 ${_kbLayoutIdx}"
    )

    # Disqualify all lists that do not exactly match the provided arguments
    _arg_idx=0;
    for _arg in "$@"; do
      for _arg_arr_list_idx in "${!_arg_arr_list[@]}"; do
        declare -n _arg_arr_ref="${_arg_arr_list[_arg_arr_list_idx]}";
        if [ "${_arg_arr_ref[_arg_idx]:-UNSET}" != "${_arg}" ]; then
          unset "_arg_arr_list[${_arg_arr_list_idx}]";
        fi
      done
      _arg_arr_list=( "${_arg_arr_list[@]}" );
      (( _arg_idx++ )) || true;
    done

    # Ensure only one argument list candidate remains
    if [ "${#_arg_arr_list[@]}" != '1' ]; then
      return 2;
    fi

    case "${_mode_str}" in
      'normal')
        ;;
      'layout_list_err')
        if [ "${_arg_arr_list[0]}" = '_arg_arr_layout_list' ]; then
          return 1;
        fi
        ;;
      'layout_list_empty')
        if [ "${_arg_arr_list[0]}" = '_arg_arr_layout_list' ]; then
          return 0;
        fi
        ;;
      'layout_list_invalid')
        if [ "${_arg_arr_list[0]}" = '_arg_arr_layout_list' ]; then
          echo 'method return time=1796676521.986502 sender=:1.16 -> destination=:1.237 serial=12074 reply_serial=2
   array [
         string "us"
         string ""
         string "English (US)"
         string "es"
         string ""
         string "Spanish"
         string "de"
         string ""
         string "German"
   ]'
          return 0;
        fi
        ;;
      'layout_idx_err')
        if [ "${_arg_arr_list[0]}" = '_arg_arr_layout_idx' ]; then
          return 1;
        fi
        ;;
      'layout_idx_empty')
        if [ "${_arg_arr_list[0]}" = '_arg_arr_layout_idx' ]; then
          return 0;
        fi
        ;;
      'layout_idx_invalid')
        if [ "${_arg_arr_list[0]}" = '_arg_arr_layout_idx' ]; then
          echo "   blargh ${_kbLayoutIdx}"
          return 0;
        fi
        ;;
      *)
        return 2;
        ;;
    esac

    # Find the output string for the argument list candidate and echo it
    for _output_info_str in "${_output_map[@]}"; do
      # -d$'\x01' makes 'read' look for a delimiter that does not exist, so
      #   the entire string is read.
      IFS='|' read -r -d$'\x01' -a _bit_list <<< "${_output_info_str}";
      if [ "${_bit_list[0]}" = "${_arg_arr_list[0]}" ]; then
        echo "${_bit_list[1]}";
        return 0;
      fi
    done

    # Should be unreachable.
    return 1;
  }
  _mock_dbus_send_normal_fn () {
    _mock_dbus_send_fn 'normal' "$@";
  }
  _mock_dbus_send_layout_list_err_fn() {
    _mock_dbus_send_fn 'layout_list_err' "$@";
  }
  _mock_dbus_send_layout_list_empty_fn() {
    _mock_dbus_send_fn 'layout_list_empty' "$@";
  }
  _mock_dbus_send_layout_list_invalid_fn() {
    _mock_dbus_send_fn 'layout_list_invalid' "$@";
  }
  _mock_dbus_send_layout_idx_err_fn() {
    _mock_dbus_send_fn 'layout_idx_err' "$@";
  }
  _mock_dbus_send_layout_idx_empty_fn() {
    _mock_dbus_send_fn 'layout_idx_empty' "$@";
  }
  _mock_dbus_send_layout_idx_invalid_fn() {
    _mock_dbus_send_fn 'layout_idx_invalid' "$@";
  }

  _assert_table=(
    # _mode_str, _layout_idx, _expect_exit_code, _expect_output
    'normal|0|0|us'
    'normal|1|0|es'
    'normal|2|0|de'
    'normal|3|2|warn: Layout index not valid, layouts were changed during detection!'
    'layout_list_err|0|1|warn: Could not get keyboard layout list!'
    'layout_list_empty|0|1|warn: Keyboard layout list info is empty!'
    'layout_list_invalid|0|1|warn: Could not parse keyboard layouts out of layout list info!'
    'layout_idx_err|0|1|warn: Could not get active layout index!'
    'layout_idx_empty|0|1|warn: Keyboard layout index info is empty!'
    'layout_idx_invalid|0|1|warn: Could not parse keyboard layout index out of layout index info!'
    'normal|-1|1|warn: Keyboard layout index is not a positive or zero integer!'
    'normal|foo|1|warn: Keyboard layout index is not a positive or zero integer!'
  )

  _ret_int=0;
  for _loop_line in "${_assert_table[@]}"; do
    IFS='|' read -r -a _bit_list <<< "${_loop_line}";
    _mode_str="${_bit_list[0]}";
    _kbLayoutIdx="${_bit_list[1]}";
    _expect_exit_code="${_bit_list[2]}";
    _expect_output="${_bit_list[3]}";
    printf '  %-40.40s' "Assert for ${_bit_list[0]}|${_bit_list[1]}" >&2;

    # bashsupport disable=BP2001
    _cm2DbusSendExe="_mock_dbus_send_${_mode_str}_fn";

    _test_output="$(_cm2EchoPlasmaKbLayoutFn 2>&1)";
    _test_exit_code="$?";

    if [ "${_test_exit_code}" = "${_expect_exit_code}" ] \
      && [ "${_test_output}" = "${_expect_output}" ]; then
      _cm2EchoFn '  ok   : echo layout function worked as expected';
    else
      _ret_int=1;
      if [ "${_test_exit_code}" != "${_expect_exit_code}" ]; then
        _msg="  fail : expected exit code ${_expect_exit_code}, ";
        _msg+="got ${_test_exit_code}";
        _cm2EchoFn "${_msg}";
      fi
      if [ "${_test_output}" != "${_expect_output}" ]; then
        _msg="  fail : expected output |${_expect_output}|, ";
        _msg+="got output |${_test_output}|"
        _cm2EchoFn "${_msg}";
      fi
    fi
  done

  return "${_ret_int}";
}
## . END _audit_cm2EchoPlasmaKbLayoutFn }

_runTestFn () {
  declare _ret_int _audit_fn_list _loop_idx _loop_fn_str;

  _ret_int=0;
  _audit_fn_list=(
    '_audit_cm2StripTagsFn'
    '_audit_cm2AssignExeVarsFn'
    '_audit_cm2EchoStackFn'
    '_audit_cm2EchoModelStrFn'
    '_audit_cm2ChkInstalledPkgFn'
    '_audit_cm2ChkPkgFn' # Includes cm2ChkInstalledVersFn
    '_audit_cm2PromptUserFn'
    '_audit_cm2TestVersFn'
    '_audit_cm2SyslogFn'
    '_audit_cm2EchoPlasmaKbLayoutFn'
  );

  _loop_idx=1;
  for _loop_fn_str in "${_audit_fn_list[@]}"; do
    _cm2EchoFn "${_loop_idx}. RUN  ${_loop_fn_str}";
    if "${_loop_fn_str}"; then
      _cm2EchoFn "${_loop_idx}. PASS ${_loop_fn_str}";
    else
      _cm2EchoFn "${_loop_idx}. FAIL ${_loop_fn_str}";
      _ret_int=1;
    fi
    (( _loop_idx++ ));
  done
  return "${_ret_int}";
}
