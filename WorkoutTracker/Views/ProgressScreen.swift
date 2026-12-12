import Charts
import SwiftUI

/// One exercise's trend: the latest value and its change since the first
/// session, a line chart, and every session as a list.
struct ProgressScreen: View {
    @Environment(WorkoutStore.self) private var store
    @State private var exercise: Exercise = .pullups
    @State private var metric: Metric = .best

    var body: some View {
        let sessions = ProgressMath.sessions(of: exercise, in: store.days)
        let metric = metric.resolved(for: exercise)
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 14) {
                ScreenTitle(text: "Progress").padding(.horizontal, 20)
                chips
            }
            .padding(.bottom, 12)
            ScrollView {
                VStack(spacing: 12) {
                    if sessions.isEmpty {
                        VStack(spacing: 6) {
                            Text("Nothing logged yet")
                                .font(.sans(16, .semibold))
                                .foregroundStyle(Theme.ink)
                            Text("Log this exercise on a workout day to see a trend.")
                                .font(.sans(14))
                                .foregroundStyle(Theme.muted)
                        }
                        .multilineTextAlignment(.center)
                        .padding(.vertical, 48)
                        .padding(.horizontal, 20)
                    } else {
                        chartCard(sessions, metric)
                        sessionList(sessions, metric)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 20)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Theme.background)
        .hiddenNavigationTitle("Progress")
    }

    private var chips: some View {
        ScrollViewReader { proxy in
        ScrollView(.horizontal) {
            HStack(spacing: 6) {
                ForEach(Exercise.allCases) { item in
                    let selected = item == exercise
                    Button {
                        exercise = item
                        withAnimation(.snappy) { proxy.scrollTo(item, anchor: .center) }
                    } label: {
                        Text(item.shortName)
                            .font(.sans(13, .semibold))
                            .foregroundStyle(selected ? Theme.navy : Theme.muted)
                            .padding(.horizontal, 14)
                            .frame(height: 34)
                            .background(
                                Capsule()
                                    .fill(selected ? Theme.surface : .clear)
                                    .shadow(color: selected ? Theme.navy.opacity(0.15) : .clear, radius: 1.5, y: 1)
                            )
                            .overlay(Capsule().strokeBorder(Theme.border))
                            .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                    .accessibilityIdentifier("chip-\(item.rawValue)")
                    .id(item)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 3)
        }
        .scrollIndicators(.hidden)
        }
    }

    private func chartCard(_ sessions: [Session], _ metric: Metric) -> some View {
        let latest = sessions.last!
        let delta = ProgressMath.delta(sessions, metric)
        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(metric.title) · \(DayKey.short(latest.date))")
                        .font(.sans(12))
                        .foregroundStyle(Theme.muted)
                    Text(Num.format(latest.value(metric)) + metric.unit)
                        .font(.numeric(28, .bold))
                        .foregroundStyle(Theme.ink)
                        .accessibilityIdentifier("latest-value")
                    Text(delta.text)
                        .font(.sans(12, .semibold))
                        .foregroundStyle(delta.isUp ? Theme.up : Theme.danger)
                        .accessibilityIdentifier("delta")
                }
                .accessibilityElement(children: .combine)
                Spacer(minLength: 0)
                metricTabs
            }
            .padding(.horizontal, 2)
            TrendChart(sessions: sessions, metric: metric)
        }
        .padding(.top, 16)
        .padding(.horizontal, 14)
        .padding(.bottom, 10)
        .card()
    }

    private var metricTabs: some View {
        let current = metric.resolved(for: exercise)
        return HStack(spacing: 0) {
            ForEach(Metric.available(for: exercise)) { item in
                let selected = item == current
                Button {
                    metric = item
                } label: {
                    Text(item.tabLabel)
                        .font(.sans(11, .semibold))
                        .foregroundStyle(selected ? .white : Theme.muted)
                        .padding(.horizontal, 8)
                        .frame(height: 26)
                        .background(selected ? Theme.accent : .clear, in: Capsule())
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
                .accessibilityIdentifier("metric-\(item.rawValue)")
            }
        }
        .padding(2)
        .overlay(Capsule().strokeBorder(Theme.border))
        .fixedSize()
    }

    private func sessionList(_ sessions: [Session], _ metric: Metric) -> some View {
        VStack(spacing: 0) {
            ForEach(sessions.reversed()) { session in
                NavigationLink(value: Route.day(session.date)) {
                    HStack(spacing: 12) {
                        Text(DayKey.short(session.date))
                            .font(.sans(13, .semibold))
                            .foregroundStyle(Theme.ink)
                            .frame(width: 78, alignment: .leading)
                        Text(Summary.entry(session.entry))
                            .font(.numeric(13, .medium))
                            .foregroundStyle(Theme.muted)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text(Num.format(session.value(metric)))
                            .font(.numeric(14, .bold))
                            .foregroundStyle(Theme.navy)
                        Chevron(size: 20)
                    }
                    .padding(.vertical, 11)
                    .padding(.horizontal, 14)
                    .accessibilityElement(children: .combine)
                }
                .buttonStyle(PressableRowStyle())
                .overlay(alignment: .bottom) {
                    if session.id != sessions.first?.id { Theme.divider.frame(height: 1) }
                }
                .accessibilityHint("Opens that day")
                .accessibilityIdentifier("session-\(session.date)")
            }
        }
        .card(shadow: false)
    }
}

/// Sessions spaced evenly left to right, oldest first; the y axis starts at
/// zero. Drag across it to read any session.
private struct TrendChart: View {
    let sessions: [Session]
    let metric: Metric

    @State private var scrub: Double?

    var body: some View {
        let values = sessions.map { $0.value(metric) }
        let top = ProgressMath.axisMax(values)
        let labeled = ProgressMath.labeledIndices(count: sessions.count)
        let last = sessions.count - 1
        let selected = scrub.map { min(max(Int($0.rounded()), 0), last) }

        Chart {
            ForEach(Array(sessions.enumerated()), id: \.element.id) { i, session in
                AreaMark(x: .value("Session", Double(i)), y: .value(metric.title, values[i]))
                    .foregroundStyle(Theme.accent.opacity(0.08))
                LineMark(x: .value("Session", Double(i)), y: .value(metric.title, values[i]))
                    .foregroundStyle(Theme.accent)
                    .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                PointMark(x: .value("Session", Double(i)), y: .value(metric.title, values[i]))
                    .symbol {
                        let size: CGFloat = i == last || i == selected ? 10 : 7
                        Circle()
                            .fill(Theme.surface)
                            .overlay(Circle().stroke(Theme.accent, lineWidth: 2))
                            .frame(width: size, height: size)
                    }
                    .accessibilityLabel(DayKey.short(session.date))
                    .accessibilityValue(Num.format(values[i]) + metric.unit)
            }
            if let selected {
                RuleMark(x: .value("Session", Double(selected)))
                    .foregroundStyle(Theme.border)
                    .lineStyle(StrokeStyle(lineWidth: 1))
                    .zIndex(-1)
                    .annotation(position: .top, spacing: 4, overflowResolution: .init(x: .fit(to: .chart), y: .disabled)) {
                        Text("\(DayKey.short(sessions[selected].date)) · \(Num.format(values[selected]))\(metric.unit)")
                            .font(.numeric(11, .semibold))
                            .foregroundStyle(Theme.ink)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Theme.surface, in: Capsule())
                            .overlay(Capsule().strokeBorder(Theme.border))
                    }
            }
        }
        .chartXScale(domain: sessions.count == 1 ? -1.0...1.0 : 0...Double(last), range: .plotDimension(startPadding: 8, endPadding: 16))
        .chartYScale(domain: 0...top)
        .chartXAxis {
            AxisMarks(values: labeled.sorted().map(Double.init)) { value in
                AxisValueLabel(anchor: .top, collisionResolution: .disabled) {
                    if let x = value.as(Double.self), sessions.indices.contains(Int(x)) {
                        Text(DayKey.monthDay(sessions[Int(x)].date))
                            .font(.numeric(10, .medium))
                            .foregroundStyle(Theme.axisLabel)
                    }
                }
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading, values: [0, top / 2, top]) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 1))
                    .foregroundStyle(Theme.divider)
                AxisValueLabel {
                    if let v = value.as(Double.self) {
                        Text(Num.format(v))
                            .font(.numeric(10, .medium))
                            .foregroundStyle(Theme.axisLabel)
                    }
                }
            }
        }
        .chartXSelection(value: $scrub)
        .chartPlotStyle { $0.padding(.top, 4) }
        .frame(height: 170)
        .accessibilityIdentifier("trend-chart")
    }
}
