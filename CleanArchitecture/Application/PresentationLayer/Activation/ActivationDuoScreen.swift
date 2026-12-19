//
//  ActivationDuoScreen.swift
//  CleanArchitecture
//

import SwiftUI

struct ActivationDuoScreen: View {
    let onContinue: () -> Void
    let onBack: () -> Void

    @State private var hasActivationDetails = true
    @State private var accountNumber = ""
    @State private var countryCode = "+855"
    @State private var phoneNumber = ""
    @FocusState private var focusedField: Field?

    private enum Field {
        case accountNumber
        case countryCode
        case phoneNumber
    }

    private var canContinue: Bool {
        !accountNumber.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !phoneNumber.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        GeometryReader { geometry in
            if geometry.size.width >= 900 {
                HStack(spacing: 0) {
                    brandPanel
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    detailPanel
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            } else {
                detailPanel
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(Color(.systemBackground).ignoresSafeArea())
        .preferredColorScheme(.light)
    }

    private var brandPanel: some View {
        ZStack(alignment: .bottomTrailing) {
            LinearGradient(
                colors: [
                    Color(red: 0.02, green: 0.10, blue: 0.24),
                    Color(red: 0.03, green: 0.22, blue: 0.42)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Image(systemName: "building.2.fill")
                .resizable()
                .scaledToFit()
                .foregroundStyle(.white.opacity(0.08))
                .frame(width: 440, height: 440)
                .padding(.trailing, 24)

            VStack(alignment: .leading, spacing: 22) {
                Text("Welcome to")
                    .font(.system(size: 30, weight: .medium))
                    .foregroundStyle(.white)

                HStack(spacing: 0) {
                    Text("CHIP MONG ")
                        .foregroundStyle(.white)
                    Text("BANK")
                        .foregroundStyle(Color(red: 0.94, green: 0.16, blue: 0.20))
                }
                .font(.system(size: 40, weight: .black))
                .minimumScaleFactor(0.7)
                .lineLimit(1)

                Text("Manage your money and grow your finances")
                    .font(.system(size: 24, weight: .regular))
                    .foregroundStyle(.white.opacity(0.92))
                    .fixedSize(horizontal: false, vertical: true)

                Spacer()

                Label("Banking made simpler", systemImage: "building.columns")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.75))
            }
            .padding(40)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .accessibilityIdentifier("activation_brand_panel")
    }

    @ViewBuilder
    private var detailPanel: some View {
        if hasActivationDetails {
            activationForm
        } else {
            placeholder
        }
    }

    private var activationForm: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    HStack {
                        Spacer()
                        backButton
                    }

                    VStack(alignment: .leading, spacing: 14) {
                        Text("Activate Chip Mong Mobile App")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundStyle(.primary)
                            .accessibilityIdentifier("activation_title")

                        Text("Enter your account number and phone number to log in to your mobile banking app.")
                            .font(.system(size: 18))
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    VStack(spacing: 16) {
                        accountNumberField

                        HStack(alignment: .top, spacing: 14) {
                            countryCodeField
                                .frame(width: 140)
                            phoneNumberField
                        }

                        Text("Your mobile number will be registered")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.leading, 14)
                    }

                    Spacer(minLength: 24)

                    Button(action: onContinue) {
                        Text("Continue")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 72)
                            .background(canContinue ? Color.green : Color(.systemGray4))
                            .clipShape(RoundedRectangle(cornerRadius: 18))
                    }
                    .disabled(!canContinue)
                    .accessibilityIdentifier("activation_continue_button")
                }
                .padding(32)
                .frame(maxWidth: .infinity, minHeight: geometry.size.height, alignment: .topLeading)
            }
        }
        .background(Color(.systemGray6))
        .accessibilityIdentifier("activation_detail_panel")
    }

    private var accountNumberField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Account Number")
                .font(.subheadline)
                .foregroundStyle(focusedField == .accountNumber ? Color.green : Color.secondary)
            TextField("", text: $accountNumber)
                .keyboardType(.numberPad)
                .focused($focusedField, equals: .accountNumber)
                .accessibilityIdentifier("activation_account_number")
        }
        .padding(.horizontal, 18)
        .frame(height: 96)
        .background(fieldBackground(isFocused: focusedField == .accountNumber))
    }

    private var countryCodeField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Country code")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            TextField("+855", text: $countryCode)
                .keyboardType(.phonePad)
                .focused($focusedField, equals: .countryCode)
                .accessibilityIdentifier("activation_country_code")
        }
        .padding(.horizontal, 16)
        .frame(height: 88)
        .background(fieldBackground(isFocused: focusedField == .countryCode))
    }

    private var phoneNumberField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Phone Number")
                .font(.subheadline)
                .foregroundStyle(focusedField == .phoneNumber ? Color.green : Color.secondary)
            TextField("", text: $phoneNumber)
                .keyboardType(.phonePad)
                .focused($focusedField, equals: .phoneNumber)
                .accessibilityIdentifier("activation_phone_number")
        }
        .padding(.horizontal, 18)
        .frame(height: 88)
        .background(fieldBackground(isFocused: focusedField == .phoneNumber))
    }

    private var placeholder: some View {
        VStack(spacing: 18) {
            HStack {
                Spacer()
                backButton
            }

            Spacer()

            Image(systemName: "rectangle.split.2x1")
                .font(.system(size: 54))
                .foregroundStyle(.secondary)
            Text("No activation details")
                .font(.title2.bold())
            Text("Start activation to enter your account and phone details.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .frame(maxWidth: 360)
            Button("Start activation") {
                hasActivationDetails = true
            }
            .buttonStyle(.borderedProminent)
            .tint(.green)
            .accessibilityIdentifier("activation_placeholder_button")

            Spacer()
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGray6))
        .accessibilityIdentifier("activation_detail_placeholder")
    }

    private var backButton: some View {
        Button {
            if hasActivationDetails {
                hasActivationDetails = false
                focusedField = nil
            } else {
                onBack()
            }
        } label: {
            Image(systemName: "chevron.left")
                .font(.title2.weight(.semibold))
                .foregroundStyle(.primary)
                .frame(width: 64, height: 64)
                .background(Circle().fill(.white.opacity(0.75)))
                .overlay(Circle().stroke(Color(.systemGray4), lineWidth: 1))
        }
        .accessibilityLabel("Back")
        .accessibilityIdentifier("activation_back_button")
    }

    private func fieldBackground(isFocused: Bool) -> some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(Color(.systemBackground))
            .overlay {
                RoundedRectangle(cornerRadius: 20)
                    .stroke(isFocused ? Color.green : Color(.systemGray4), lineWidth: isFocused ? 2 : 1)
            }
    }
}
