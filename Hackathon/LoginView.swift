//
//  LoginView.swift
//  Syllabus Survivor
//
//  Realistic demo login. No actual auth — fakes a 1.5s delay.
//

import SwiftUI

struct LoginView: View {
    @ObservedObject var vm: SyllabusViewModel
    @State private var email = ""
    @State private var password = ""
    @FocusState private var focusedField: Field?

    private enum Field { case email, password }

    var body: some View {
        ZStack {
            // Background gradient (matches login_demo.html)
            LinearGradient(
                colors: [
                    Color(hex: "E0E7FF"),
                    Color(hex: "FFFFFF"),
                    Color(hex: "DCFCE7"),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 0) {
                    Spacer().frame(height: 60)

                    loginCard
                        .padding(.horizontal, Spacing.containerPadding)

                    Spacer().frame(height: 40)
                }
            }
        }
    }

    // MARK: Login Card

    private var loginCard: some View {
        VStack(spacing: Spacing.lg) {

            // Header
            VStack(spacing: Spacing.sm) {
                ZStack {
                    RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
                        .fill(Color.focusBlue)
                        .frame(width: 56, height: 56)
                        .shadow(color: Color.focusBlue.opacity(0.2), radius: 12, x: 0, y: 6)

                    Image(systemName: "graduationcap.fill")
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundStyle(.white)
                }

                Text("Syllabus Survivor")
                    .font(AppFont.h1())
                    .foregroundStyle(Color.onSurface)
                    .padding(.top, Spacing.xs)

                Text("Securely sync your courses and deadlines.")
                    .font(AppFont.bodyMd())
                    .foregroundStyle(Color.onSurfaceVariant)
                    .multilineTextAlignment(.center)
            }

            // Form
            VStack(spacing: Spacing.md) {

                // Email
                FormField(
                    label: "School Email Address",
                    icon: "envelope",
                    placeholder: "student@imsa.edu",
                    text: $email,
                    isSecure: false
                )
                .focused($focusedField, equals: .email)
                .submitLabel(.next)
                .onSubmit { focusedField = .password }

                // Password
                FormField(
                    label: "Password",
                    icon: "lock",
                    placeholder: "••••••••",
                    text: $password,
                    isSecure: true,
                    trailing: AnyView(
                        Button("Forgot?") {}
                            .font(AppFont.labelCaps())
                            .tracking(0.5)
                            .foregroundStyle(Color.focusBlue)
                    )
                )
                .focused($focusedField, equals: .password)
                .submitLabel(.go)
                .onSubmit { Task { await login() } }

                // Error
                if let err = vm.loginError {
                    Text(err)
                        .font(AppFont.bodyMd())
                        .foregroundStyle(.white)
                        .padding(Spacing.sm)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.panicRed)
                        .clipShape(RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
                }

                // Primary action
                Button {
                    Task { await login() }
                } label: {
                    HStack {
                        if vm.isAuthenticating {
                            ProgressView().tint(.white).scaleEffect(0.85)
                        }
                        Text(vm.isAuthenticating ? "Authenticating..." : "Log In")
                            .font(.system(size: 14, weight: .semibold))
                            .tracking(0.8)
                            .textCase(.uppercase)
                        if !vm.isAuthenticating {
                            Image(systemName: "arrow.right")
                                .font(.system(size: 13, weight: .bold))
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.focusBlue)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
                }
                .disabled(vm.isAuthenticating)
                .padding(.top, Spacing.xs)
            }

            // Divider
            HStack(spacing: Spacing.sm) {
                Rectangle().fill(Color.outlineVariant).frame(height: 0.5)
                SectionLabel(text: "Or", color: .outline)
                Rectangle().fill(Color.outlineVariant).frame(height: 0.5)
            }

            // Canvas SSO
            Button {
                Task { await login() }
            } label: {
                HStack(spacing: Spacing.sm) {
                    Image(systemName: "globe")
                        .foregroundStyle(Color.growthGreen)
                    Text("Log in with Canvas")
                        .font(.system(size: 14, weight: .semibold))
                        .tracking(0.8)
                        .textCase(.uppercase)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.surfaceLowest)
                .foregroundStyle(Color.onSurface)
                .clipShape(RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
                        .strokeBorder(Color.outlineVariant, lineWidth: 0.5)
                )
            }
            .disabled(vm.isAuthenticating)
        }
        .padding(Spacing.xl)
        .background(
            RoundedRectangle(cornerRadius: Radius.xl, style: .continuous)
                .fill(.ultraThinMaterial)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Radius.xl, style: .continuous)
                .strokeBorder(Color.outlineVariant.opacity(0.5), lineWidth: 0.5)
        )
        .shadow(color: Color.focusBlue.opacity(0.08), radius: 32, x: 0, y: 8)
    }

    private func login() async {
        await vm.demoLogin(email: email, password: password)
    }
}

// MARK: - Form Field

private struct FormField: View {
    let label: String
    let icon: String
    let placeholder: String
    @Binding var text: String
    let isSecure: Bool
    var trailing: AnyView? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                SectionLabel(text: label, color: .onSurface)
                Spacer()
                if let trailing = trailing { trailing }
            }

            HStack(spacing: Spacing.sm) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundStyle(Color.outline)
                    .frame(width: 20)

                Group {
                    if isSecure {
                        SecureField(placeholder, text: $text)
                    } else {
                        TextField(placeholder, text: $text)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                    }
                }
                .font(AppFont.bodyMd())
                .foregroundStyle(Color.onSurface)
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, 14)
            .background(Color.surfaceLowest)
            .clipShape(RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
                    .strokeBorder(Color.outlineVariant, lineWidth: 0.5)
            )
        }
    }
}
