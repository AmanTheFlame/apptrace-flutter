/// Contract for installing and removing a global uncaught-error hook.
///
/// Mirrors Android's `CrashHandler`: [install] is idempotent and [uninstall]
/// restores whatever handler was active before [install].
abstract interface class CrashHandler {
  void install();
  void uninstall();
}
