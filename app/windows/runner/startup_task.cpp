// Starting with Windows from the Microsoft Store package (MSIX, ADR 0014).
// A packaged app cannot use the registry's Run key; Windows starts it with
// the startup task declared in its manifest (`startup_task` in pubspec.yaml).
// Called from lib/platform/windows_startup_task.dart.

#include <windows.h>

#include <appmodel.h>
#include <winrt/Windows.ApplicationModel.h>
#include <winrt/Windows.Foundation.h>

namespace {

constexpr wchar_t kTaskId[] = L"OffScreenStartup";

constexpr int kNotPackaged = -1;
constexpr int kFailed = -2;

}  // namespace

// Turns the task on or off. Returns whether it is on now (1 or 0): Windows
// refuses to turn it on after the user turned it off in Task Manager or in
// Windows Settings. Blocks: call it from a background thread.
extern "C" __declspec(dllexport) int SetStartupTask(int enabled) {
  UINT32 length = 0;
  if (::GetCurrentPackageFullName(&length, nullptr) !=
      ERROR_INSUFFICIENT_BUFFER) {
    return kNotPackaged;
  }
  using winrt::Windows::ApplicationModel::StartupTask;
  using winrt::Windows::ApplicationModel::StartupTaskState;
  const HRESULT com = ::CoInitializeEx(nullptr, COINIT_MULTITHREADED);
  int result = kFailed;
  try {
    const StartupTask task = StartupTask::GetAsync(kTaskId).get();
    StartupTaskState state = task.State();
    if (enabled && state == StartupTaskState::Disabled) {
      state = task.RequestEnableAsync().get();
    } else if (!enabled && state == StartupTaskState::Enabled) {
      task.Disable();
      state = task.State();
    }
    result = state == StartupTaskState::Enabled ||
                     state == StartupTaskState::EnabledByPolicy
                 ? 1
                 : 0;
  } catch (const winrt::hresult_error&) {
    // kFailed.
  }
  if (SUCCEEDED(com)) ::CoUninitialize();
  return result;
}
