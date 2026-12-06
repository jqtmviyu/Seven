import AppKit

extension AppDelegate {
    @objc func selectionTranslate() { handleSelectionHotKey() }

    @objc func translateAndReplace() {
        guard let pid = NSWorkspace.shared.frontmostApplication?.processIdentifier,
              pid != ProcessInfo.processInfo.processIdentifier else { return }
        cancelSelectionWork()
        inputReplacement.start(pid: pid)
    }

    internal func handleSelectionHotKey() {
        inputReplacement.cancel()
        let anchor = NSEvent.mouseLocation
        let targetPID = NSWorkspace.shared.frontmostApplication?.processIdentifier
        cancelSelectionWork()
        model.cancel()
        let generation = selectionGate.begin()
        selectionTask = Task { [weak self, selectionReader] in
            guard let self else { return }
            do {
                let selection = try await selectionReader.readSelection(applicationPID: targetPID)
                guard selectionGate.accepts(generation), !Task.isCancelled else { return }
                await logger.record(.info, "selection_read_succeeded", metadata: [
                    "characters": String(selection.text.count),
                    "has_bounds": String(selection.appKitBounds != nil)
                ])
                model.prepareSelectedText(selection.text)
                presentPanel(near: anchor, avoiding: selection.appKitBounds)
                model.translate()
                selectionGate.finish(generation)
                selectionTask = nil
            } catch is CancellationError {
                return
            } catch let error as SelectionReadError {
                guard selectionGate.accepts(generation), !Task.isCancelled else { return }
                await logger.record(.warning, "selection_read_failed", metadata: ["reason": String(describing: type(of: error))])
                guard !Task.isCancelled, selectionGate.finish(generation) else { return }
                selectionTask = nil
                Self.routeSelectionFailure(error, model: model) {
                    self.presentPanel(near: anchor)
                }
            } catch {
                guard selectionGate.accepts(generation), !Task.isCancelled else { return }
                await logger.record(.warning, "selection_read_failed", metadata: ["reason": "unknown"])
                Self.routeSelectionFailure(.noSelection, model: model) {
                    self.presentPanel(near: anchor)
                }
                selectionGate.finish(generation)
                selectionTask = nil
            }
        }
    }

    static func routeSelectionFailure(
        _ error: SelectionReadError,
        model: TranslationModel,
        authorize: ((PermissionGuide.Permission) -> Void)? = nil,
        presentAlert: @MainActor (NSAlert) -> NSApplication.ModalResponse = { AppAlert.runModal($0) },
        present: () -> Void
    ) {
        if error == .accessibilityPermission {
            AppAlert.confirmPermission(.accessibility, present: presentAlert, authorize: authorize)
            return
        }
        model.presentSelectionError(error)
        present()
    }

    internal func cancelSelectionWork() {
        selectionGate.invalidate()
        selectionTask?.cancel()
        selectionTask = nil
    }
}
