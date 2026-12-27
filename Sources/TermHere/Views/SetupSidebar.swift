import SwiftUI

struct SetupSidebar: View {
    @Binding var selection: SetupSection

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 12) {
                BrandMark(size: 47)

                VStack(alignment: .leading, spacing: 1) {
                    Text("TermHere")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                    Text("Finder → terminal")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                }
            }
            .padding(.top, 34)
            .padding(.horizontal, 24)

            Text("Open the folder in front of you, without digging through Finder menus.")
                .font(.callout)
                .foregroundStyle(.white.opacity(0.74))
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 24)
                .padding(.horizontal, 24)

            VStack(spacing: 7) {
                ForEach(Array(SetupSection.allCases.enumerated()), id: \.element.id) { index, section in
                    Button {
                        selection = section
                    } label: {
                        HStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(selection == section ? .white : .white.opacity(0.12))
                                    .frame(width: 29, height: 29)

                                if section == .finder {
                                    Image(systemName: section.symbolName)
                                        .font(.system(size: 12, weight: .semibold))
                                } else {
                                    Text("\(index + 1)")
                                        .font(.caption.weight(.bold))
                                }
                            }
                            .foregroundStyle(selection == section ? Color.accentColor : .white)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(section.title)
                                    .font(.callout.weight(.semibold))
                                Text(section.subtitle)
                                    .font(.caption2)
                                    .foregroundStyle(.white.opacity(0.62))
                                    .lineLimit(1)
                            }

                            Spacer()
                        }
                        .padding(.horizontal, 11)
                        .padding(.vertical, 9)
                        .background(
                            selection == section ? .white.opacity(0.13) : .clear,
                            in: RoundedRectangle(cornerRadius: 11, style: .continuous)
                        )
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.top, 28)
            .padding(.horizontal, 13)

            Spacer()

            UpdateButton()
                .padding(.top, 12)

            HStack(alignment: .top, spacing: 9) {
                Image(systemName: "moon.zzz.fill")
                    .foregroundStyle(.mint)
                Text("No menu-bar item. No background helper. Click, open, quit.")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.68))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(14)
            .background(.black.opacity(0.16), in: RoundedRectangle(cornerRadius: 13))
            .padding(18)
        }
        .foregroundStyle(.white)
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.16, green: 0.08, blue: 0.34),
                    Color(red: 0.14, green: 0.19, blue: 0.42),
                    Color(red: 0.08, green: 0.31, blue: 0.42)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }
}

struct BrandMark: View {
    let size: CGFloat

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.24, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [.white.opacity(0.98), .mint.opacity(0.9)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Path { path in
                let width = size * 0.55
                let height = size * 0.34
                let origin = CGPoint(x: size * 0.22, y: size * 0.35)
                path.move(to: CGPoint(x: origin.x, y: origin.y))
                path.addLine(to: CGPoint(x: origin.x + width * 0.34, y: origin.y))
                path.addLine(to: CGPoint(x: origin.x + width * 0.45, y: origin.y - height * 0.23))
                path.addLine(to: CGPoint(x: origin.x + width, y: origin.y - height * 0.23))
                path.addLine(to: CGPoint(x: origin.x + width, y: origin.y + height))
                path.addLine(to: CGPoint(x: origin.x, y: origin.y + height))
                path.closeSubpath()
            }
            .fill(Color(red: 0.17, green: 0.12, blue: 0.34))

            HStack(spacing: size * 0.04) {
                Text("›")
                Text("_")
            }
            .font(.system(size: size * 0.23, weight: .black, design: .monospaced))
            .foregroundStyle(.white)
            .offset(y: size * 0.07)
        }
        .frame(width: size, height: size)
        .shadow(color: .black.opacity(0.2), radius: size * 0.1, y: size * 0.06)
    }
}
