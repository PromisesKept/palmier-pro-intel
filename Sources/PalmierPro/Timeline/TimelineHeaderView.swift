import AppKit

/// Fixed track header column drawn to the left of the scrollable timeline.
final class TimelineHeaderView: NSView {
    unowned var editor: EditorViewModel

    var requestCanvasRedraw: (() -> Void)?

    private static let headerBg = AppTheme.Background.surface.cgColor
    private static let labelAttrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: AppTheme.FontSize.sm, weight: .medium),
        .foregroundColor: AppTheme.Text.secondary,
    ]

    /// Rects for mute/hide/sync-lock buttons, indexed by track. Used for hit testing.
    var muteButtonRects: [Int: NSRect] = [:]
    var hideButtonRects: [Int: NSRect] = [:]
    var syncLockButtonRects: [Int: NSRect] = [:]
    var deleteButtonRects: [Int: NSRect] = [:]
    var dragHandleRects: [Int: NSRect] = [:]
    private var addVideoTrackRect: NSRect = .zero
    private var addAudioTrackRect: NSRect = .zero

    init(editor: EditorViewModel) {
        self.editor = editor
        super.init(frame: .zero)
        wantsLayer = true
        layer?.backgroundColor = Self.headerBg
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override var isFlipped: Bool { true }

    override func draw(_ dirtyRect: NSRect) {
        guard let ctx = NSGraphicsContext.current?.cgContext else { return }

        // Background
        ctx.setFillColor(Self.headerBg)
        ctx.fill(bounds)

        let rulerBottom = bounds.origin.y + Layout.rulerHeight - 0.5
        ctx.setFillColor(AppTheme.Border.primary.cgColor)
        ctx.fill(NSRect(x: 0, y: rulerBottom, width: bounds.width, height: 1))

        addVideoTrackRect = addTrackButtonRect(column: 0)
        addAudioTrackRect = addTrackButtonRect(column: 1)
        drawAddTrackButton(title: "+V", rect: addVideoTrackRect, context: ctx)
        drawAddTrackButton(title: "+A", rect: addAudioTrackRect, context: ctx)

        // Clip drawing below the ruler so headers don't overlap it when scrolled
        let clipTop = bounds.origin.y + Layout.rulerHeight
        ctx.clip(to: NSRect(x: bounds.origin.x, y: clipTop, width: bounds.width, height: bounds.height))

        muteButtonRects.removeAll()
        hideButtonRects.removeAll()
        syncLockButtonRects.removeAll()
        deleteButtonRects.removeAll()
        dragHandleRects.removeAll()
        let stripWidth: CGFloat = 3
        let iconSize = AppTheme.IconSize.xxs
        let iconConfig = NSImage.SymbolConfiguration(pointSize: AppTheme.FontSize.xs, weight: .regular)
        let headerWidth = bounds.width

        let geo = TimelineGeometry(editor: editor, bounds: bounds)

        for (i, track) in editor.timeline.tracks.enumerated() {
            let y = geo.trackY(at: i)
            let h = geo.trackHeight(at: i)

            // Lift the row being dragged
            if reorderDrag?.id == track.id {
                ctx.setFillColor(AppTheme.Background.prominent.cgColor)
                ctx.fill(NSRect(x: 0, y: y, width: headerWidth, height: h))
            }

            // Color-coded left border strip
            ctx.setFillColor(track.type.themeColor.cgColor)
            ctx.fill(NSRect(x: 0, y: y, width: stripWidth, height: h))

            // Drag handle (reorder grip)
            let gripX = stripWidth + 6
            let gripRect = NSRect(x: gripX, y: y + (h - iconSize) / 2, width: iconSize, height: iconSize)
            drawSymbol("line.3.horizontal", in: gripRect, tint: AppTheme.Text.secondary.withAlphaComponent(0.4), config: iconConfig, context: ctx)
            dragHandleRects[i] = gripRect.insetBy(dx: -4, dy: -4)

            // Track label
            let str = NSAttributedString(string: editor.timelineTrackDisplayLabel(at: i), attributes: Self.labelAttrs)
            let labelSize = str.size()
            let labelY = y + (h - labelSize.height) / 2
            str.draw(at: NSPoint(x: gripX + iconSize + 6, y: labelY))


            let iconY = y + (h - iconSize) / 2
            let rightmostX = headerWidth - iconSize - 6
            let syncX = rightmostX - iconSize - AppTheme.Spacing.xs
            let deleteX = syncX - iconSize - AppTheme.Spacing.xs

            deleteButtonRects[i] = drawToggleIcon(
                x: deleteX, y: iconY, size: iconSize, config: iconConfig, context: ctx,
                active: true, onSymbol: "trash", offSymbol: "trash"
            )

            syncLockButtonRects[i] = drawToggleIcon(
                x: syncX, y: iconY, size: iconSize, config: iconConfig, context: ctx,
                active: track.syncLocked, onSymbol: "link", offSymbol: "personalhotspot.slash"
            )
            if track.type == .audio {
                muteButtonRects[i] = drawToggleIcon(
                    x: rightmostX, y: iconY, size: iconSize, config: iconConfig, context: ctx,
                    active: !track.muted, onSymbol: "speaker.wave.2.fill", offSymbol: "speaker.slash.fill"
                )
            } else {
                hideButtonRects[i] = drawToggleIcon(
                    x: rightmostX, y: iconY, size: iconSize, config: iconConfig, context: ctx,
                    active: !track.hidden, onSymbol: "eye", offSymbol: "eye.slash"
                )
            }

            // White border at top of first track and bottom of every track
            if i == 0 {
                ctx.setFillColor(AppTheme.Border.primary.cgColor)
                ctx.fill(NSRect(x: 0, y: y, width: headerWidth, height: 1))
            }
            let handleY = y + h - 1
            ctx.setFillColor(AppTheme.Border.primary.cgColor)
            ctx.fill(NSRect(x: 0, y: handleY, width: headerWidth, height: 1))
        }

        // Thick divider between the video zone and the audio zone,
        let z = editor.zones
        if z.videoTrackCount > 0, z.audioTrackCount > 0 {
            let dividerY = geo.trackY(at: z.firstAudioIndex)
            ctx.setFillColor(AppTheme.Border.divider.cgColor)
            ctx.fill(NSRect(x: 0, y: dividerY - 1, width: headerWidth, height: 2))
        }
    }

    /// Draw a toggleable SF Symbol button; returns the hit-test rect (padded).
    private func drawToggleIcon(
        x: CGFloat, y: CGFloat, size: CGFloat,
        config: NSImage.SymbolConfiguration, context: CGContext,
        active: Bool, onSymbol: String, offSymbol: String
    ) -> NSRect {
        let rect = NSRect(x: x, y: y, width: size, height: size)
        let tint = active ? AppTheme.Text.secondary : AppTheme.Text.secondary.withAlphaComponent(0.3)
        drawSymbol(active ? onSymbol : offSymbol, in: rect, tint: tint, config: config, context: context)
        return rect.insetBy(dx: -4, dy: -4)
    }

    private func addTrackButtonRect(column: Int) -> NSRect {
        let size = NSSize(width: 30, height: 18)
        let gap: CGFloat = 6
        let totalWidth = size.width * 2 + gap
        let x = bounds.midX - totalWidth / 2 + CGFloat(column) * (size.width + gap)
        let y = bounds.origin.y + (Layout.rulerHeight - size.height) / 2
        return NSRect(origin: NSPoint(x: x, y: y), size: size)
    }

    private func drawAddTrackButton(title: String, rect: NSRect, context: CGContext) {
        let path = NSBezierPath(roundedRect: rect, xRadius: AppTheme.Radius.sm, yRadius: AppTheme.Radius.sm)
        context.setFillColor(AppTheme.Background.prominent.cgColor)
        path.fill()
        context.setStrokeColor(AppTheme.Border.subtle.cgColor)
        context.setLineWidth(AppTheme.BorderWidth.hairline)
        path.stroke()

        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: AppTheme.FontSize.xxs, weight: .semibold),
            .foregroundColor: AppTheme.Text.secondary,
        ]
        let string = NSAttributedString(string: title, attributes: attrs)
        let size = string.size()
        string.draw(at: NSPoint(x: rect.midX - size.width / 2, y: rect.midY - size.height / 2))
    }

    private func drawSymbol(_ name: String, in rect: NSRect, tint: NSColor, config: NSImage.SymbolConfiguration, context: CGContext) {
        guard let img = NSImage(systemSymbolName: name, accessibilityDescription: nil)?
            .withSymbolConfiguration(config) else { return }
        let symbolSize = img.size
        let drawRect = NSRect(x: rect.midX - symbolSize.width / 2, y: rect.midY - symbolSize.height / 2, width: symbolSize.width, height: symbolSize.height)
        let tinted = NSImage(size: drawRect.size, flipped: true) { drawRect in
            tint.set()
            img.draw(in: drawRect, from: .zero, operation: .sourceOver, fraction: 1.0)
            drawRect.fill(using: .sourceAtop)
            return true
        }
        tinted.draw(in: drawRect, from: .zero, operation: .sourceOver, fraction: 1.0)
    }

    // MARK: - Input handling (mute/hide/resize)

    private var resizeDrag: (trackIndex: Int, originalHeight: CGFloat)?
    private var reorderDrag: (id: String, before: Timeline)?

    private func hitTestResizeHandle(at point: NSPoint) -> Int? {
        let geo = TimelineGeometry(editor: editor, bounds: bounds)
        for i in editor.timeline.tracks.indices {
            let trackBottom = geo.trackY(at: i) + geo.trackHeight(at: i)
            if abs(point.y - trackBottom) <= TrackSize.resizeHandleZone {
                return i
            }
        }
        return nil
    }

    override func mouseDown(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)

        if addVideoTrackRect.contains(point) {
            addVideoTrack(at: 0)
            return
        }
        if addAudioTrackRect.contains(point) {
            addAudioTrack(at: editor.timeline.tracks.count)
            return
        }

        for (ti, rect) in deleteButtonRects {
            if rect.contains(point) {
                removeTrack(at: ti)
                return
            }
        }

        for (ti, rect) in muteButtonRects {
            if rect.contains(point) {
                editor.toggleTrackMute(trackIndex: ti)
                needsDisplay = true
                return
            }
        }
        for (ti, rect) in hideButtonRects {
            if rect.contains(point) {
                editor.toggleTrackHidden(trackIndex: ti)
                needsDisplay = true
                return
            }
        }
        for (ti, rect) in syncLockButtonRects {
            if rect.contains(point) {
                editor.toggleTrackSyncLock(trackIndex: ti)
                needsDisplay = true
                return
            }
        }

        for (ti, rect) in dragHandleRects {
            if rect.contains(point) {
                reorderDrag = (editor.timeline.tracks[ti].id, editor.timeline)
                NSCursor.closedHand.set()
                return
            }
        }

        if let ti = hitTestResizeHandle(at: point) {
            resizeDrag = (ti, editor.timeline.tracks[ti].displayHeight)
        }
    }

    override func rightMouseDown(with event: NSEvent) {
        let menu = NSMenu()
        let point = convert(event.locationInWindow, from: nil)
        let geo = TimelineGeometry(editor: editor, bounds: bounds)
        let trackIndex = editor.timeline.tracks.isEmpty || point.y < geo.trackY(at: 0) ? nil : geo.trackAt(y: Double(point.y))
        let insertionIndex = trackIndex.flatMap { editor.timeline.tracks.indices.contains($0) ? $0 : nil }

        if let trackIndex = insertionIndex {
            let track = editor.timeline.tracks[trackIndex]

            let enabledItem = NSMenuItem(
                title: track.type == .audio ? (track.muted ? "Unmute Track" : "Mute Track") : (track.hidden ? "Show Track" : "Hide Track"),
                action: #selector(performToggleTrackEnabled(_:)),
                keyEquivalent: ""
            )
            enabledItem.target = self
            enabledItem.representedObject = trackIndex
            menu.addItem(enabledItem)

            let syncItem = NSMenuItem(
                title: track.syncLocked ? "Unlock Sync" : "Lock Sync",
                action: #selector(performToggleTrackSync(_:)),
                keyEquivalent: ""
            )
            syncItem.target = self
            syncItem.representedObject = trackIndex
            menu.addItem(syncItem)

            let moveUp = NSMenuItem(title: "Move Track Up", action: #selector(performMoveTrackUp(_:)), keyEquivalent: "")
            moveUp.target = self
            moveUp.representedObject = trackIndex
            moveUp.isEnabled = canMoveTrack(at: trackIndex, by: -1)
            menu.addItem(moveUp)

            let moveDown = NSMenuItem(title: "Move Track Down", action: #selector(performMoveTrackDown(_:)), keyEquivalent: "")
            moveDown.target = self
            moveDown.representedObject = trackIndex
            moveDown.isEnabled = canMoveTrack(at: trackIndex, by: 1)
            menu.addItem(moveDown)

            let heightItem = NSMenuItem(title: "Track Height", action: nil, keyEquivalent: "")
            let heightMenu = NSMenu()
            for option in [("Small", TrackSize.minHeight), ("Normal", CGFloat(50)), ("Large", CGFloat(96)), ("Tall", TrackSize.maxHeight)] {
                let item = NSMenuItem(title: option.0, action: #selector(performSetTrackHeight(_:)), keyEquivalent: "")
                item.target = self
                item.representedObject = ["trackIndex": trackIndex, "height": option.1] as [String: Any]
                item.state = abs(track.displayHeight - option.1) < 0.5 ? .on : .off
                heightMenu.addItem(item)
            }
            heightItem.submenu = heightMenu
            menu.addItem(heightItem)

            if track.type != .audio {
                let opacityItem = NSMenuItem(title: "Opacity", action: nil, keyEquivalent: "")
                let opacityMenu = NSMenu()
                for value in [1.0, 0.75, 0.5, 0.25, 0.0] {
                    let item = NSMenuItem(title: "\(Int(value * 100))%", action: #selector(performSetTrackOpacity(_:)), keyEquivalent: "")
                    item.target = self
                    item.representedObject = ["trackIndex": trackIndex, "opacity": value] as [String: Any]
                    item.state = abs(track.opacity - value) < 0.005 ? .on : .off
                    opacityMenu.addItem(item)
                }
                opacityItem.submenu = opacityMenu
                menu.addItem(opacityItem)
            }

            menu.addItem(.separator())

            let deleteTrack = NSMenuItem(title: "Delete Track", action: #selector(performDeleteTrack(_:)), keyEquivalent: "")
            deleteTrack.target = self
            deleteTrack.representedObject = trackIndex
            menu.addItem(deleteTrack)

            menu.addItem(.separator())
        }

        let addVideoTrack = NSMenuItem(title: "Add Video Track", action: #selector(performAddVideoTrack(_:)), keyEquivalent: "")
        addVideoTrack.target = self
        addVideoTrack.representedObject = insertionIndex
        menu.addItem(addVideoTrack)

        let addAudioTrack = NSMenuItem(title: "Add Audio Track", action: #selector(performAddAudioTrack(_:)), keyEquivalent: "")
        addAudioTrack.target = self
        addAudioTrack.representedObject = insertionIndex
        menu.addItem(addAudioTrack)

        NSMenu.popUpContextMenu(menu, with: event, for: self)
    }

    @objc private func performAddVideoTrack(_ sender: Any?) {
        let index = (sender as? NSMenuItem)?.representedObject as? Int ?? 0
        addVideoTrack(at: index)
    }

    @objc private func performAddAudioTrack(_ sender: Any?) {
        let index = (sender as? NSMenuItem)?.representedObject as? Int ?? editor.timeline.tracks.count
        addAudioTrack(at: index + 1)
    }

    @objc private func performDeleteTrack(_ sender: Any?) {
        guard let index = (sender as? NSMenuItem)?.representedObject as? Int else { return }
        removeTrack(at: index)
    }

    @objc private func performToggleTrackEnabled(_ sender: Any?) {
        guard let index = (sender as? NSMenuItem)?.representedObject as? Int,
              editor.timeline.tracks.indices.contains(index) else { return }
        if editor.timeline.tracks[index].type == .audio {
            editor.toggleTrackMute(trackIndex: index)
        } else {
            editor.toggleTrackHidden(trackIndex: index)
        }
        needsDisplay = true
        requestCanvasRedraw?()
    }

    @objc private func performToggleTrackSync(_ sender: Any?) {
        guard let index = (sender as? NSMenuItem)?.representedObject as? Int else { return }
        editor.toggleTrackSyncLock(trackIndex: index)
        needsDisplay = true
        requestCanvasRedraw?()
    }

    @objc private func performMoveTrackUp(_ sender: Any?) {
        guard let index = (sender as? NSMenuItem)?.representedObject as? Int else { return }
        moveTrack(at: index, by: -1)
    }

    @objc private func performMoveTrackDown(_ sender: Any?) {
        guard let index = (sender as? NSMenuItem)?.representedObject as? Int else { return }
        moveTrack(at: index, by: 1)
    }

    @objc private func performSetTrackHeight(_ sender: Any?) {
        guard let info = (sender as? NSMenuItem)?.representedObject as? [String: Any],
              let trackIndex = info["trackIndex"] as? Int,
              let height = info["height"] as? CGFloat else { return }
        editor.setTrackHeight(trackIndex: trackIndex, height: height)
        needsDisplay = true
        requestCanvasRedraw?()
    }

    @objc private func performSetTrackOpacity(_ sender: Any?) {
        guard let info = (sender as? NSMenuItem)?.representedObject as? [String: Any],
              let trackIndex = info["trackIndex"] as? Int,
              let opacity = info["opacity"] as? Double else { return }
        editor.setTrackOpacity(trackIndex: trackIndex, opacity: opacity)
        needsDisplay = true
        requestCanvasRedraw?()
    }

    private func addVideoTrack(at index: Int) {
        _ = editor.insertTrack(at: index, type: .video)
        needsDisplay = true
        requestCanvasRedraw?()
    }

    private func addAudioTrack(at index: Int) {
        _ = editor.insertTrack(at: index, type: .audio)
        needsDisplay = true
        requestCanvasRedraw?()
    }

    private func removeTrack(at index: Int) {
        guard editor.timeline.tracks.indices.contains(index) else { return }
        editor.removeTrack(id: editor.timeline.tracks[index].id)
        needsDisplay = true
        requestCanvasRedraw?()
    }

    private func canMoveTrack(at index: Int, by delta: Int) -> Bool {
        guard editor.timeline.tracks.indices.contains(index) else { return false }
        let target = index + delta
        guard editor.timeline.tracks.indices.contains(target) else { return false }
        return editor.timeline.tracks[index].type == editor.timeline.tracks[target].type
    }

    private func moveTrack(at index: Int, by delta: Int) {
        guard canMoveTrack(at: index, by: delta) else { return }
        let before = editor.timeline
        let id = editor.timeline.tracks[index].id
        editor.reorderTrackLive(id: id, to: index + delta)
        editor.commitTrackReorder(before: before)
        needsDisplay = true
        requestCanvasRedraw?()
    }

    override func mouseDragged(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)

        if let drag = reorderDrag {
            let geo = TimelineGeometry(editor: editor, bounds: bounds)
            editor.reorderTrackLive(id: drag.id, to: geo.trackAt(y: Double(point.y)))
            NSCursor.closedHand.set()
            needsDisplay = true
            requestCanvasRedraw?()
            return
        }

        guard let drag = resizeDrag else { return }
        let geo = TimelineGeometry(editor: editor, bounds: bounds)
        let trackTop = geo.trackY(at: drag.trackIndex)
        let newHeight = max(TrackSize.minHeight, min(TrackSize.maxHeight, point.y - trackTop))
        if editor.timeline.tracks[drag.trackIndex].displayHeight != newHeight {
            editor.timeline.tracks[drag.trackIndex].displayHeight = newHeight
            needsDisplay = true
        }
    }

    override func mouseUp(with event: NSEvent) {
        if let drag = reorderDrag {
            reorderDrag = nil
            editor.commitTrackReorder(before: drag.before)
            needsDisplay = true
            return
        }

        guard let drag = resizeDrag else { return }
        let finalHeight = editor.timeline.tracks[drag.trackIndex].displayHeight
        if finalHeight != drag.originalHeight {
            editor.timeline.tracks[drag.trackIndex].displayHeight = drag.originalHeight
            editor.setTrackHeight(trackIndex: drag.trackIndex, height: finalHeight)
        }
        resizeDrag = nil
        needsDisplay = true
    }

    override func mouseMoved(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        if dragHandleRects.values.contains(where: { $0.contains(point) }) {
            NSCursor.openHand.set()
        } else if deleteButtonRects.values.contains(where: { $0.contains(point) }) {
            NSCursor.pointingHand.set()
        } else if hitTestResizeHandle(at: point) != nil {
            NSCursor.resizeUpDown.set()
        } else {
            NSCursor.arrow.set()
        }
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        for area in trackingAreas { removeTrackingArea(area) }
        addTrackingArea(NSTrackingArea(
            rect: bounds,
            options: [.mouseMoved, .activeInKeyWindow, .inVisibleRect],
            owner: self
        ))
    }
}
