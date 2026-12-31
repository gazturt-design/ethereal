import SwiftUI

struct RootView: View {
    @StateObject private var signer = SignerService()

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.04, green: 0.04, blue: 0.06)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        header
                        statusCard
                        uploadCard
                        optionsCard
                        actionSection
                        if !signer.logs.isEmpty {
                            logsCard
                        }
                    }
                    .padding(20)
                }
            }
            .navigationBarHidden(true)
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 0.63, green: 0.47, blue: 1.0), Color(red: 0.49, green: 0.36, blue: 1.0)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 44, height: 44)
                Text("E")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("Ethereal")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text("IPA Signer")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Color.white.opacity(0.55))
            }
            Spacer()
        }
    }

    private var statusCard: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(signer.isReady ? Color.green : Color.orange)
                .frame(width: 8, height: 8)
                .shadow(color: signer.isReady ? .green.opacity(0.6) : .orange.opacity(0.6), radius: 4)
            Text(signer.statusText)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(Color.white.opacity(0.7))
            Spacer()
        }
        .padding(14)
        .background(Color.white.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }

    private var uploadCard: some View {
        VStack(spacing: 12) {
            Image(systemName: "doc.badge.plus")
                .font(.system(size: 28))
                .foregroundColor(Color(red: 0.63, green: 0.47, blue: 1.0))
            Text(signer.selectedFileName ?? "Select unsigned IPA")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
            Text(signer.selectedFileName == nil ? "Files app \u00b7 On My iPhone / iCloud" : "Ready to sign")
                .font(.system(size: 12))
                .foregroundColor(Color.white.opacity(0.45))

            Button {
                signer.pickIPA()
            } label: {
                Text(signer.selectedFileName == nil ? "Browse IPA" : "Change file")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(Color.white.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [6]))
                .foregroundColor(Color(red: 0.63, green: 0.47, blue: 1.0).opacity(0.45))
        )
    }

    private var optionsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            optionRow("Prefer longest-lived certificate", $signer.preferLongest)
            optionRow("Generate mobileconfig", $signer.includeMobileconfig)
            optionRow("Optimize for this device", $signer.optimizeForDevice)
        }
        .padding(16)
        .background(Color.white.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }

    private func optionRow(_ title: String, _ binding: Binding<Bool>) -> some View {
        Toggle(isOn: binding) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color.white.opacity(0.85))
        }
        .toggleStyle(SwitchToggleStyle(tint: Color(red: 0.63, green: 0.47, blue: 1.0)))
    }

    private var actionSection: some View {
        VStack(spacing: 12) {
            Button {
                Task { await signer.sign() }
            } label: {
                HStack {
                    if signer.isSigning {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    }
                    Text(signer.isSigning ? "Signing\u2026" : "Sign IPA")
                        .font(.system(size: 16, weight: .bold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    LinearGradient(
                        colors: [Color(red: 0.63, green: 0.47, blue: 1.0), Color(red: 0.49, green: 0.36, blue: 1.0)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .opacity(signer.canSign ? 1 : 0.4)
            }
            .disabled(!signer.canSign || signer.isSigning)
            .buttonStyle(.plain)

            if let result = signer.lastResult {
                VStack(spacing: 10) {
                    Text("Signed")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color.green)
                    if let ipaURL = result.signedIPA {
                        ShareLink(item: ipaURL) {
                            labelButton("Share signed IPA", systemImage: "square.and.arrow.up")
                        }
                    }
                    if let configURL = result.mobileconfig {
                        ShareLink(item: configURL) {
                            labelButton("Share mobileconfig", systemImage: "gearshape")
                        }
                    }
                }
                .padding(.top, 4)
            }
        }
    }

    private func labelButton(_ title: String, systemImage: String) -> some View {
        HStack {
            Image(systemName: systemImage)
            Text(title)
                .font(.system(size: 14, weight: .semibold))
        }
        .foregroundColor(.white)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color.white.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private var logsCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Activity")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(Color.white.opacity(0.5))
            ForEach(signer.logs.suffix(8), id: \.self) { line in
                Text(line)
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundColor(Color.white.opacity(0.65))
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.03))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
