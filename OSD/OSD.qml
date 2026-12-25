pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.VectorImage
import Quickshell
import Quickshell.Services.Pipewire
import qs.services as Services
import qs.Common

Scope {
	id: root

	property bool osd: false
	property bool showVolume: false
	property bool showBrightness: false
	// Bind the pipewire node so its volume will be tracked
	PwObjectTracker {
		objects: [ Pipewire.defaultAudioSink ]
	}

	Connections {
		target: Pipewire.defaultAudioSink?.audio

		function onVolumeChanged() {
			root.osd = true
			root.showVolume = true
			hideTimer.restart()
		}
	}

	Connections {
		target: Services.Brightness

		function onRawBrightnessChanged() {
			root.osd = true
			root.showBrightness = true
			hideTimer.restart()
		}
	}

	Timer {
		id: hideTimer
		interval: 1000
		onTriggered: {
			root.osd = false
			root.showVolume = false
			root.showBrightness = false
		}
	}

	// The OSD window will be created and destroyed based on shouldShowOsd.
	// PanelWindow.visible could be set instead of using a loader, but using
	// a loader will reduce the memory overhead when the window isn't open.
	LazyLoader {
		active: root.osd

		PanelWindow {
			// Since the panel's screen is unset, it will be picked by the compositor
			// when the window is created. Most compositors pick the current active monitor.

			anchors.bottom: true
			margins.bottom: screen.height / 12
			exclusiveZone: 0

			implicitWidth: 400
			implicitHeight: root.showVolume && root.showBrightness ? 100 : 50
			color: "transparent"

			// An empty click mask prevents the window from blocking mouse events.
			mask: Region {}

			Rectangle {
				anchors.fill: parent
				radius: root.showVolume && root.showBrightness ? 16 : height / 2
				color: Theme.background

				ColumnLayout {
					anchors {
						fill: parent
						leftMargin: 10
						rightMargin: 15
					}
					spacing: 0

					RowLayout {
						visible: root.showVolume

						VectorImage {
							Layout.preferredWidth: 30
							Layout.preferredHeight: 30
							preferredRendererType: VectorImage.CurveRenderer
							source: {
								const muted = Pipewire.defaultAudioSink?.audio.muted
								const volume = Pipewire.defaultAudioSink?.audio.volume;
								
								if (muted) return Qt.resolvedUrl(Quickshell.shellPath("Icons/speaker-xmark-w.svg"))
								if (volume > 0.66) return Qt.resolvedUrl(Quickshell.shellPath("Icons/speaker-wave-2-w.svg"))
								if (volume > 0.33) return Qt.resolvedUrl(Quickshell.shellPath("Icons/speaker-wave-1-w.svg"))
								return Qt.resolvedUrl(Quickshell.shellPath("Icons/speaker-w.svg"))
							}
						}

						Rectangle {
							// Stretches to fill all left-over space
							Layout.fillWidth: true

							implicitHeight: 10
							radius: 20
							color: Theme.muted

							Rectangle {
								anchors {
									left: parent.left
									top: parent.top
									bottom: parent.bottom
								}

								implicitWidth: parent.width * Math.min((Pipewire.defaultAudioSink?.audio.volume ?? 0), 1)
								radius: parent.radius
							}
						}
					}

					RowLayout {
						visible: root.showBrightness

						VectorImage {
							Layout.preferredWidth: 30
							Layout.preferredHeight: 30
							preferredRendererType: VectorImage.CurveRenderer
							source: Qt.resolvedUrl(Quickshell.shellPath("Icons/brightness-w.svg"))
						}

						Rectangle {
							// Stretches to fill all left-over space
							Layout.fillWidth: true

							implicitHeight: 10
							radius: 20
							color: Theme.muted

							Rectangle {
								anchors {
									left: parent.left
									top: parent.top
									bottom: parent.bottom
								}

								implicitWidth: parent.width * Math.min(((Services.Brightness.rawBrightness / 100) ?? 0), 1)
								radius: parent.radius
							}
						}
					}
				}
			}
		}
	}
}
