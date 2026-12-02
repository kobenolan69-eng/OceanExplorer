import SwiftUI
import Combine

private enum OceanStyle {
    static let ink = Color(red: 0.025, green: 0.075, blue: 0.12)
    static let panel = Color(red: 0.055, green: 0.14, blue: 0.19)
    static let line = Color(red: 0.19, green: 0.36, blue: 0.4)
    static let aqua = Color(red: 0.36, green: 0.88, blue: 0.79)
    static let muted = Color(red: 0.55, green: 0.69, blue: 0.7)
    static let orange = Color(red: 1, green: 0.65, blue: 0.35)
}

struct ContentView: View {
    @StateObject private var game = GameModel()
    private let clock = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.035, green: 0.15, blue: 0.2), OceanStyle.ink, Color(red: 0.015, green: 0.035, blue: 0.07)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                masthead
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 22) {
                        switch game.phase {
                        case .station: stationScreen
                        case .diving: diveScreen
                        case .debrief: debriefScreen
                        }
                    }
                    .padding(.horizontal, 22)
                    .padding(.top, 14)
                    .padding(.bottom, 30)
                }
            }
        }
        .foregroundStyle(.white)
        .onReceive(clock) { _ in game.tick() }
        .animation(.easeInOut(duration: 0.35), value: game.phase)
    }

    private var masthead: some View {
        HStack(spacing: 10) {
            Image(systemName: "water.waves")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(OceanStyle.aqua)
            Text("PELAGIC")
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .tracking(3)
            Spacer()
            HStack(spacing: 6) {
                Image(systemName: "circle.hexagongrid.fill")
                    .font(.system(size: 12))
                    .foregroundStyle(OceanStyle.orange)
                Text("\(game.credits) CR")
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
            }
            .padding(.horizontal, 11)
            .padding(.vertical, 8)
            .background(.white.opacity(0.06), in: Capsule())
        }
        .padding(.horizontal, 22)
        .padding(.top, 8)
        .padding(.bottom, 12)
    }

    private var stationScreen: some View {
        VStack(alignment: .leading, spacing: 22) {
            VStack(alignment: .leading, spacing: 7) {
                eyebrow("EXPEDITION LOG  /  \(String(format: "%02d", game.dives + 1))")
                Text("THE DEEP\nIS CALLING.")
                    .font(.system(size: 38, weight: .black, design: .rounded))
                    .tracking(-1.5)
                    .lineSpacing(-3)
                Text("Descend straight into the unknown.\nEvery metre is a little farther from the light.")
                    .font(.system(size: 14))
                    .foregroundStyle(OceanStyle.muted)
                    .lineSpacing(4)
            }

            stationDepthCard

            HStack(spacing: 10) {
                statCard(value: "\(game.deepest)m", label: "DEEPEST")
                statCard(value: "\(game.finds)", label: "DISCOVERIES")
                statCard(value: "\(game.dives)", label: "EXPEDITIONS")
            }

            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    eyebrow("WORKSHOP")
                    Spacer()
                    Text("MAX LEVEL 03")
                        .font(.system(size: 9, weight: .medium, design: .monospaced))
                        .foregroundStyle(OceanStyle.muted)
                }
                ForEach(Equipment.allCases) { equipment in
                    upgradeRow(equipment)
                }
            }

            Button(action: game.startDive) {
                HStack {
                    Image(systemName: "arrow.down.to.line")
                    Text("BEGIN DESCENT")
                        .tracking(2)
                    Spacer()
                    Image(systemName: "arrow.right")
                }
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .foregroundStyle(OceanStyle.ink)
                .padding(.horizontal, 18)
                .frame(height: 56)
                .background(OceanStyle.aqua, in: RoundedRectangle(cornerRadius: 16))
            }
            .buttonStyle(.plain)
        }
    }

    private var stationDepthCard: some View {
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 22)
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.08, green: 0.29, blue: 0.34), OceanStyle.panel],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            VStack(alignment: .leading, spacing: 13) {
                HStack {
                    eyebrow("YOUR BATHYSPHERE")
                    Spacer()
                    Circle().fill(OceanStyle.aqua).frame(width: 6, height: 6)
                    Text("READY")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundStyle(OceanStyle.aqua)
                }
                HStack(alignment: .lastTextBaseline, spacing: 6) {
                    Text("\(game.pressureLabel)")
                        .font(.system(size: 38, weight: .light, design: .rounded))
                        .monospacedDigit()
                    Text("m")
                        .font(.system(size: 13, weight: .medium, design: .monospaced))
                        .foregroundStyle(OceanStyle.muted)
                    Spacer()
                    Image(systemName: "scope")
                        .font(.system(size: 28, weight: .ultraLight))
                        .foregroundStyle(OceanStyle.aqua.opacity(0.8))
                }
                Text("CURRENT PRESSURE RATING")
                    .font(.system(size: 9, weight: .medium, design: .monospaced))
                    .tracking(1.5)
                    .foregroundStyle(OceanStyle.muted)
            }
            .padding(18)
        }
        .frame(height: 138)
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(OceanStyle.line.opacity(0.5), lineWidth: 1))
    }

    private var diveScreen: some View {
        VStack(alignment: .leading, spacing: 17) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    eyebrow("LIVE DESCENT")
                    Text(depthZone)
                        .font(.system(size: 21, weight: .semibold, design: .rounded))
                }
                Spacer()
                Text(game.message)
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .tracking(0.5)
                    .foregroundStyle(game.availableDiscovery == nil ? OceanStyle.muted : OceanStyle.aqua)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 130)
            }

            BathysphereWindow(depth: game.depth, hasSignal: game.availableDiscovery != nil)
                .frame(height: 225)

            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(game.depthLabel)
                    .font(.system(size: 42, weight: .light, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText())
                Text("METRES")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .tracking(2)
                    .foregroundStyle(OceanStyle.muted)
                Spacer()
                Text("MAX \(game.pressureLabel)m")
                    .font(.system(size: 9, weight: .medium, design: .monospaced))
                    .foregroundStyle(OceanStyle.muted)
            }

            oxygenPanel

            if let discovery = game.availableDiscovery {
                discoveryCard(discovery)
            } else if let discovery = game.lastDiscovery {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(OceanStyle.aqua)
                    Text("LOGGED: \(discovery.name.uppercased())")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .tracking(0.7)
                    Spacer()
                    Text("+\(discovery.reward + game.sonarLevel * 5) CR")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundStyle(OceanStyle.aqua)
                }
                .padding(13)
                .background(OceanStyle.panel.opacity(0.8), in: RoundedRectangle(cornerRadius: 13))
            } else {
                HStack(spacing: 10) {
                    Image(systemName: "dot.radiowaves.left.and.right")
                        .foregroundStyle(OceanStyle.aqua)
                    Text("SONAR IS LISTENING")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .tracking(0.8)
                    Spacer()
                    Text("AIR \(game.oxygen)%")
                        .font(.system(size: 10, weight: .medium, design: .monospaced))
                        .foregroundStyle(OceanStyle.muted)
                }
                .padding(13)
                .background(OceanStyle.panel.opacity(0.8), in: RoundedRectangle(cornerRadius: 13))
            }

            HStack(spacing: 10) {
                Button(action: game.descend) {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.down")
                        Text("DESCEND 25m")
                    }
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .tracking(0.5)
                    .foregroundStyle(OceanStyle.ink)
                    .frame(maxWidth: .infinity)
                    .frame(height: 53)
                    .background(OceanStyle.aqua, in: RoundedRectangle(cornerRadius: 14))
                }
                .disabled(game.oxygen <= 2 || game.depth >= game.pressureLimit)
                .opacity(game.oxygen <= 2 || game.depth >= game.pressureLimit ? 0.45 : 1)

                Button(action: game.surface) {
                    Image(systemName: "arrow.up.to.line")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 53, height: 53)
                        .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 14))
                }
                .accessibilityLabel("Return to surface")
            }
            Text("DESCENT IS VERTICAL ONLY  ·  SURFACE WHENEVER YOU CHOOSE")
                .font(.system(size: 8, weight: .medium, design: .monospaced))
                .tracking(0.7)
                .foregroundStyle(OceanStyle.muted)
                .frame(maxWidth: .infinity)
        }
    }

    private var oxygenPanel: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                Label("OXYGEN", systemImage: "wind")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .tracking(1.2)
                    .foregroundStyle(OceanStyle.muted)
                Spacer()
                Text("\(game.oxygen) / \(game.oxygenCapacity)%")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(game.oxygen < 25 ? OceanStyle.orange : .white)
                    .contentTransition(.numericText())
            }
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule().fill(.white.opacity(0.09))
                    Capsule()
                        .fill(game.oxygen < 25 ? OceanStyle.orange : OceanStyle.aqua)
                        .frame(width: geometry.size.width * CGFloat(game.oxygen) / CGFloat(max(game.oxygenCapacity, 1)))
                }
            }
            .frame(height: 7)
        }
        .padding(15)
        .background(OceanStyle.panel, in: RoundedRectangle(cornerRadius: 15))
        .overlay(RoundedRectangle(cornerRadius: 15).stroke(OceanStyle.line.opacity(0.35), lineWidth: 1))
    }

    private func discoveryCard(_ discovery: Discovery) -> some View {
        HStack(alignment: .center, spacing: 13) {
            Image(systemName: "sparkle")
                .font(.system(size: 18))
                .foregroundStyle(OceanStyle.aqua)
                .frame(width: 38, height: 38)
                .background(OceanStyle.aqua.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 4) {
                eyebrow("NEW SONAR CONTACT")
                Text(discovery.name)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                Text(discovery.note)
                    .font(.system(size: 10))
                    .foregroundStyle(OceanStyle.muted)
                    .lineLimit(2)
            }
            Spacer(minLength: 3)
            Button(action: game.scan) {
                Text("SCAN")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .tracking(1)
                    .foregroundStyle(OceanStyle.ink)
                    .padding(.horizontal, 13)
                    .padding(.vertical, 11)
                    .background(OceanStyle.aqua, in: Capsule())
            }
            .disabled(game.oxygen <= 3)
            .opacity(game.oxygen <= 3 ? 0.45 : 1)
        }
        .padding(13)
        .background(OceanStyle.panel, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(OceanStyle.aqua.opacity(0.35), lineWidth: 1))
    }

    private var debriefScreen: some View {
        VStack(alignment: .leading, spacing: 22) {
            VStack(alignment: .leading, spacing: 8) {
                eyebrow("EXPEDITION COMPLETE")
                Text("BACK IN\nTHE LIGHT.")
                    .font(.system(size: 36, weight: .black, design: .rounded))
                    .tracking(-1.4)
                    .lineSpacing(-3)
                Text(game.message == "SAFE RETURN" ? "A safe return. The deep will be waiting." : "The oxygen ran out. Your bathysphere surfaced automatically.")
                    .font(.system(size: 13))
                    .foregroundStyle(OceanStyle.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }

            VStack(spacing: 0) {
                debriefRow(label: "MAXIMUM DEPTH", value: "\(game.depth)m")
                Divider().overlay(OceanStyle.line.opacity(0.5))
                debriefRow(label: "OXYGEN REMAINING", value: "\(game.oxygen)%")
                Divider().overlay(OceanStyle.line.opacity(0.5))
                debriefRow(label: "NEW DATA CREDIT", value: "\(game.credits) CR")
                if let discovery = game.lastDiscovery {
                    Divider().overlay(OceanStyle.line.opacity(0.5))
                    debriefRow(label: "LAST DISCOVERY", value: discovery.name)
                }
            }
            .padding(.horizontal, 16)
            .background(OceanStyle.panel, in: RoundedRectangle(cornerRadius: 18))

            Button(action: game.returnToStation) {
                HStack {
                    Text("RETURN TO STATION")
                        .tracking(1.5)
                    Spacer()
                    Image(systemName: "arrow.right")
                }
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundStyle(OceanStyle.ink)
                .padding(.horizontal, 18)
                .frame(height: 55)
                .background(OceanStyle.aqua, in: RoundedRectangle(cornerRadius: 15))
            }
            .buttonStyle(.plain)
        }
    }

    private var depthZone: String {
        switch game.depth {
        case ..<100: "Sunlit water"
        case ..<300: "Twilight zone"
        case ..<700: "The midnight zone"
        case ..<1_200: "Abyssal plain"
        default: "Hadal depths"
        }
    }

    private func upgradeRow(_ equipment: Equipment) -> some View {
        let level = game.level(for: equipment)
        let cost = game.cost(for: equipment)
        let maxed = level >= 3
        return HStack(spacing: 12) {
            Image(systemName: equipment.symbol)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(OceanStyle.aqua)
                .frame(width: 38, height: 38)
                .background(OceanStyle.aqua.opacity(0.09), in: RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 3) {
                Text(equipment.title)
                    .font(.system(size: 12, weight: .semibold))
                Text(equipment.subtitle)
                    .font(.system(size: 9))
                    .foregroundStyle(OceanStyle.muted)
                    .lineLimit(1)
            }
            Spacer(minLength: 4)
            HStack(spacing: 4) {
                ForEach(0..<3, id: \.self) { index in
                    Circle()
                        .fill(index < level ? OceanStyle.aqua : .white.opacity(0.13))
                        .frame(width: 5, height: 5)
                }
            }
            Button {
                game.purchase(equipment)
            } label: {
                Text(maxed ? "MAX" : "\(cost)")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundStyle(maxed ? OceanStyle.muted : (game.credits >= cost ? OceanStyle.ink : OceanStyle.muted))
                    .frame(minWidth: 44, minHeight: 34)
                    .background(maxed ? .white.opacity(0.05) : (game.credits >= cost ? OceanStyle.aqua : .white.opacity(0.07)), in: Capsule())
            }
            .disabled(maxed || game.credits < cost)
            .accessibilityLabel(maxed ? "\(equipment.title), maximum level" : "Upgrade \(equipment.title) for \(cost) credits")
        }
        .padding(12)
        .background(OceanStyle.panel.opacity(0.78), in: RoundedRectangle(cornerRadius: 15))
        .overlay(RoundedRectangle(cornerRadius: 15).stroke(OceanStyle.line.opacity(0.3), lineWidth: 1))
    }

    private func statCard(value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(value)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Text(label)
                .font(.system(size: 8, weight: .medium, design: .monospaced))
                .tracking(0.6)
                .foregroundStyle(OceanStyle.muted)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 13)
        .background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 14))
    }

    private func debriefRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 9, weight: .medium, design: .monospaced))
                .tracking(0.6)
                .foregroundStyle(OceanStyle.muted)
            Spacer()
            Text(value)
                .font(.system(size: 12, weight: .semibold, design: .monospaced))
        }
        .padding(.vertical, 15)
    }

    private func eyebrow(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 9, weight: .bold, design: .monospaced))
            .tracking(1.6)
            .foregroundStyle(OceanStyle.aqua)
    }
}

private struct BathysphereWindow: View {
    let depth: Int
    let hasSignal: Bool

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.08, green: 0.35, blue: 0.4).opacity(max(0.22, 0.72 - Double(depth) / 2_500)),
                        Color(red: 0.025, green: 0.11, blue: 0.18),
                        Color(red: 0.012, green: 0.035, blue: 0.08)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                ForEach(0..<18, id: \.self) { index in
                    Circle()
                        .fill(.white.opacity(index.isMultiple(of: 4) ? 0.17 : 0.09))
                        .frame(width: index.isMultiple(of: 3) ? 3 : 2)
                        .position(
                            x: CGFloat((index * 47 + 23) % 347) / 347 * geometry.size.width,
                            y: CGFloat((index * 61 + 17) % 191) / 191 * geometry.size.height
                        )
                }
                VStack(spacing: 0) {
                    Capsule().fill(Color(red: 0.5, green: 0.68, blue: 0.67).opacity(0.65)).frame(width: 3, height: 48)
                    ZStack {
                        Circle()
                            .fill(OceanStyle.aqua.opacity(0.12))
                            .frame(width: 125, height: 125)
                            .blur(radius: 18)
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color(red: 0.82, green: 0.72, blue: 0.49), Color(red: 0.43, green: 0.38, blue: 0.29), Color(red: 0.19, green: 0.2, blue: 0.19)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 68, height: 68)
                            .overlay(Circle().stroke(Color(red: 0.94, green: 0.82, blue: 0.55).opacity(0.8), lineWidth: 2))
                            .overlay {
                                Circle()
                                    .fill(Color(red: 0.07, green: 0.24, blue: 0.27))
                                    .frame(width: 37, height: 37)
                                    .overlay(Circle().stroke(OceanStyle.aqua.opacity(0.7), lineWidth: 2))
                                    .overlay(alignment: .topTrailing) {
                                        Circle().fill(.white.opacity(0.55)).frame(width: 6, height: 6).padding(10)
                                    }
                            }
                            .overlay(alignment: .bottom) {
                                Capsule().fill(.black.opacity(0.36)).frame(width: 47, height: 5).offset(y: 8)
                            }
                    }
                    .overlay(alignment: .leading) {
                        Circle().fill(hasSignal ? OceanStyle.aqua : .orange.opacity(0.8))
                            .frame(width: 6, height: 6)
                            .shadow(color: OceanStyle.aqua, radius: 8)
                            .offset(x: -38, y: 1)
                    }
                    Capsule().fill(Color(red: 0.5, green: 0.68, blue: 0.67).opacity(0.65)).frame(width: 3, height: 24)
                }
                .offset(y: CGFloat((depth / 25) % 9 - 4))

                VStack {
                    HStack {
                        Label("VIEWPORT 01", systemImage: "viewfinder")
                        Spacer()
                        Text("REC  ●")
                    }
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .tracking(0.8)
                    .foregroundStyle(.white.opacity(0.65))
                    Spacer()
                    HStack {
                        Text("CAM 01   ·   \(depth)m")
                        Spacer()
                        Image(systemName: "waveform.path")
                    }
                    .font(.system(size: 8, weight: .medium, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.55))
                }
                .padding(14)
            }
            .clipShape(RoundedRectangle(cornerRadius: 22))
            .overlay(RoundedRectangle(cornerRadius: 22).stroke(OceanStyle.line, lineWidth: 1))
        }
    }
}
