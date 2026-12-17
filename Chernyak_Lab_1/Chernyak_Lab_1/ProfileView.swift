import SwiftUI
import PhotosUI
import UIKit

struct ProfileView: View {
    let onBack: () -> Void
    let onLogout: () -> Void
    let onReset: () -> Bool

    @AppStorage(ProfileStorage.firstNameKey) private var firstName = ""
    @AppStorage(ProfileStorage.lastNameKey) private var lastName = ""
    @AppStorage(ProfileStorage.phoneKey) private var phone = ""
    @AppStorage(ProfileStorage.notesKey) private var notes = ""
    @AppStorage(ProfileStorage.photoKey) private var photoData = Data()
    @AppStorage(ProfileStorage.emojiKey) private var emoji = ""

    @State private var selectedPhoto: PhotosPickerItem?
    @State private var showResetAlert = false
    @State private var showResetError = false
    @State private var showPhotoError = false
    @State private var isLeaving = false

    init(onBack: @escaping () -> Void, onLogout: @escaping () -> Void, onReset: @escaping () -> Bool) {
        self.onBack = onBack
        self.onLogout = onLogout
        self.onReset = onReset
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        VStack(spacing: 8) {
                            avatar
                            Text("Выбрать фото")
                                .foregroundStyle(Color(uiColor: AppPalette.sand))
                        }
                    }
                    if !photoData.isEmpty {
                        Button("Удалить фото", role: .destructive) {
                            selectedPhoto = nil
                            photoData = Data()
                        }
                    }

                    TextField("Имя", text: limitedName($firstName), prompt: Text("Имя").foregroundColor(Color(uiColor: AppPalette.muted)))
                        .modifier(ProfileFieldStyle())
                    TextField("Фамилия", text: limitedName($lastName), prompt: Text("Фамилия").foregroundColor(Color(uiColor: AppPalette.muted)))
                        .modifier(ProfileFieldStyle())
                    TextField("Номер телефона", text: $phone, prompt: Text("Номер телефона").foregroundColor(Color(uiColor: AppPalette.muted)))
                        .modifier(ProfileFieldStyle(textColor: phone.isEmpty || PhoneValidator.isValid(phone) ? AppPalette.ink : AppPalette.fieldError))
                        .keyboardType(.phonePad)
                    if !phone.isEmpty && !PhoneValidator.isValid(phone) {
                        Text("Введите российский номер телефона")
                            .font(.caption)
                            .foregroundStyle(Color(uiColor: AppPalette.error))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    Text("Заметки")
                        .foregroundStyle(Color(uiColor: AppPalette.cream))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    TextEditor(text: $notes)
                        .frame(minHeight: 180)
                        .scrollContentBackground(.hidden)
                        .foregroundStyle(Color(uiColor: AppPalette.ink))
                        .tint(Color(uiColor: AppPalette.ink))
                        .padding(8)
                        .background(Color(uiColor: AppPalette.cream), in: RoundedRectangle(cornerRadius: 12))

                    Button("К продуктам") {
                        isLeaving = true
                        onBack()
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(Color(uiColor: AppPalette.ink))
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background(Color(uiColor: AppPalette.sand), in: RoundedRectangle(cornerRadius: 12))
                }
                .padding(20)
            }
            .background(Color(uiColor: AppPalette.background).ignoresSafeArea())
            .toolbarBackground(Color(uiColor: AppPalette.background), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Профиль")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        isLeaving = true
                        onLogout()
                    } label: {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                    }
                    .accessibilityLabel("Выйти")
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(role: .destructive) {
                        showResetAlert = true
                    } label: {
                        Image(systemName: "trash")
                            .foregroundStyle(Color(uiColor: AppPalette.error))
                    }
                    .accessibilityLabel("Сбросить регистрацию")
                }
            }
            .alert("Сбросить регистрацию?", isPresented: $showResetAlert) {
                Button("Отмена", role: .cancel) {}
                Button("Сбросить", role: .destructive) {
                    isLeaving = true
                    if !onReset() {
                        isLeaving = false
                        showResetError = true
                    }
                }
            } message: {
                Text("Все данные пользователя будут удалены.")
            }
            .alert("Не удалось сбросить регистрацию", isPresented: $showResetError) {
                Button("OK", role: .cancel) {}
            }
            .alert("Не удалось загрузить фото", isPresented: $showPhotoError) {
                Button("OK", role: .cancel) {}
            }
        }
        .tint(Color(uiColor: AppPalette.sand))
        .preferredColorScheme(.dark)
        .onAppear {
            if emoji.isEmpty {
                emoji = ["😀", "😎", "🐱", "🐶", "🦊", "🐼", "🐻"].randomElement() ?? "😀"
            }
        }
        .task(id: selectedPhoto) { @MainActor in
            guard let item = selectedPhoto else { return }
            do {
                guard let data = try await item.loadTransferable(type: Data.self),
                      let image = UIImage(data: data) else {
                    if !Task.isCancelled && !isLeaving { showPhotoError = true }
                    return
                }
                guard !Task.isCancelled, !isLeaving, selectedPhoto == item else { return }
                let scale = min(1, 600 / max(image.size.width, image.size.height))
                let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
                let format = UIGraphicsImageRendererFormat()
                format.scale = 1
                let resized = UIGraphicsImageRenderer(size: size, format: format).image { _ in
                    image.draw(in: CGRect(origin: .zero, size: size))
                }
                if let compressed = resized.jpegData(compressionQuality: 0.8) {
                    photoData = compressed
                }
            } catch {
                if !Task.isCancelled && !isLeaving { showPhotoError = true }
            }
        }
    }

    private var avatar: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(uiColor: AppPalette.cream))
            if let image = UIImage(data: photoData) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Text(emoji.isEmpty ? "😀" : emoji)
                    .font(.system(size: 70))
            }
        }
        .frame(width: 150, height: 150)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func limitedName(_ value: Binding<String>) -> Binding<String> {
        Binding(get: { value.wrappedValue }, set: { value.wrappedValue = String($0.prefix(20)) })
    }
}

private struct ProfileFieldStyle: ViewModifier {
    var textColor = AppPalette.ink

    func body(content: Content) -> some View {
        content
            .textFieldStyle(.plain)
            .foregroundStyle(Color(uiColor: textColor))
            .tint(Color(uiColor: AppPalette.ink))
            .padding(14)
            .background(Color(uiColor: AppPalette.cream), in: RoundedRectangle(cornerRadius: 12))
    }
}
