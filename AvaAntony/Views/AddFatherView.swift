//
//  AddFatherView.swift
//  AvaAntony
//
//  Created by Kerolos Magdy on 01/11/2025.
//

import SwiftUI
import PhotosUI
import UIKit

@available(iOS 17.0, *)
struct AddFatherView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Image picker
    @State private var selectedImage: PhotosPickerItem?
    @State private var profileImageData: Data?
    
    // Dynamic custom categories
    struct EditableField: Identifiable, Hashable {
        let id = UUID()
        var key: String = ""
        var value: String = ""
        var imageData: Data? = nil // For document images
    }
    
    // Track image pickers for documents
    @State private var documentImagePickers: [UUID: PhotosPickerItem] = [:]
    struct EditableCategory: Identifiable, Hashable {
        let id = UUID()
        var title: String = "قسم جديد"
        var fields: [EditableField] = []
    }
    @State private var customCategories: [EditableCategory] = []

    // Standard sections as editable categories
    @State private var personalInfoCategory: EditableCategory = EditableCategory(title: "البيانات الشخصية", fields: [])
    @State private var monasticLifeCategory: EditableCategory = EditableCategory(title: "حياة الرهبنة", fields: [])
    @State private var documentsCategory: EditableCategory = EditableCategory(title: "المستندات", fields: [])
    
    // Name field (required) - kept separate for validation
    @State private var name: String = ""
    
    // Work/Service Records - Using editable structure
    struct EditableRecord: Identifiable {
        let id = UUID()
        var workOrService: String = ""
        var dateFrom: String = ""
        var dateTo: String = ""
        var notes: String = ""
    }
    
    @State private var workServiceRecords: [EditableRecord] = []
    
    // Callback to add father
    var onAdd: (Father) -> Void
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                LinearGradient(
                    colors: [
                        Color(.systemBackground),
                        Color(.systemBackground).opacity(0.8)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Profile Image Section
                        profileImageSection
                        
                        // Name field (required, separate)
                        nameFieldSection
                        
                        // Personal Information Section (Editable)
                        editableCategorySection(category: $personalInfoCategory, icon: "person.text.rectangle.fill", color: .blue)
                        
                        // Monastic Life Section (Editable)
                        editableCategorySection(category: $monasticLifeCategory, icon: "building.columns.fill", color: .purple)
                        
                        // Documents Section (Image-based)
                        documentsImageSection(category: $documentsCategory)
                        
                        // Work/Service Records Section
                        workServiceRecordsSection

                        // Custom Categories Editor
                        customCategoriesSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 20)
                }
            }
            .navigationTitle("إضافة أب جديد")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("إلغاء") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("حفظ") {
                        saveFather()
                    }
                    .fontWeight(.semibold)
                    .disabled(name.isEmpty)
                }
            }
            .onChange(of: selectedImage) { _, newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self) {
                        profileImageData = data
                    }
                }
            }
        }
    }
    
    // MARK: - Profile Image Section
    private var profileImageSection: some View {
        VStack(spacing: 16) {
            Text("صورة الملف الشخصي")
                .font(.system(size: 18, weight: .bold))
            
            PhotosPicker(selection: $selectedImage, matching: .images) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.blue.opacity(0.2), Color.purple.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 120, height: 120)
                    
                    if let imageData = profileImageData,
                       let uiImage = UIImage(data: imageData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 120, height: 120)
                            .clipShape(Circle())
                    } else {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.blue)
                    }
                    
                    // Edit overlay
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            ZStack {
                                Circle()
                                    .fill(Color.blue)
                                    .frame(width: 36, height: 36)
                                
                                Image(systemName: "camera.fill")
                                    .foregroundColor(.white)
                                    .font(.system(size: 16))
                            }
                            .offset(x: 8, y: -8)
                        }
                    }
                }
                .frame(width: 120, height: 120)
            }
            
            if profileImageData != nil {
                Button {
                    profileImageData = nil
                    selectedImage = nil
                } label: {
                    Text("حذف الصورة")
                        .font(.system(size: 14))
                        .foregroundColor(.red)
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 4)
        )
    }
    
    // MARK: - Name Field Section
    private var nameFieldSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Text("*")
                    .foregroundColor(.red)
                Text("الاسم")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.secondary)
            }
            
            HStack(spacing: 12) {
                Image(systemName: "person.fill")
                    .foregroundColor(.blue)
                    .frame(width: 20)
                
                TextField("أدخل الاسم", text: $name)
                    .textFieldStyle(.plain)
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemGray6))
            )
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 4)
        )
    }
    
    // MARK: - Editable Category Section
    private func editableCategorySection(category: Binding<EditableCategory>, icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                
                TextField("عنوان القسم", text: category.title)
                    .font(.system(size: 20, weight: .bold))
                    .textFieldStyle(.plain)
                
                Spacer()
                
                Button {
                    if category.wrappedValue.fields.isEmpty {
                        category.wrappedValue.fields.append(EditableField())
                    }
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(color)
                        .font(.system(size: 20))
                }
            }
            
            Divider()
            
            if category.wrappedValue.fields.isEmpty {
                VStack(spacing: 12) {
                    Text("لا توجد حقول")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                        .padding(.vertical, 8)
                    
                    Button {
                        category.wrappedValue.fields.append(EditableField())
                    } label: {
                        Label("إضافة حقل", systemImage: "plus.circle")
                            .font(.system(size: 14))
                    }
                }
            }
            
            ForEach(Array(category.wrappedValue.fields.enumerated()), id: \.element.id) { index, field in
                HStack(spacing: 8) {
                    TextField("العنوان", text: Binding(
                        get: { category.wrappedValue.fields[index].key },
                        set: { category.wrappedValue.fields[index].key = $0 }
                    ))
                    .textFieldStyle(.roundedBorder)
                    
                    TextField("القيمة", text: Binding(
                        get: { category.wrappedValue.fields[index].value },
                        set: { category.wrappedValue.fields[index].value = $0 }
                    ))
                    .textFieldStyle(.roundedBorder)
                    
                    Button {
                        category.wrappedValue.fields.remove(at: index)
                    } label: {
                        Image(systemName: "trash.fill")
                            .foregroundColor(.red)
                            .font(.system(size: 16))
                    }
                }
            }
            
            if !category.wrappedValue.fields.isEmpty {
                Button {
                    category.wrappedValue.fields.append(EditableField())
                } label: {
                    Label("إضافة حقل آخر", systemImage: "plus.circle")
                        .font(.system(size: 14))
                }
                .padding(.top, 8)
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 4)
        )
    }
    
    // MARK: - Documents Image Section
    @State private var showImageSourcePicker = false
    @State private var showCamera = false
    @State private var showPhotoLibrary = false
    @State private var selectedFieldId: UUID?
    @State private var cameraImage: UIImage?
    
    private func documentsImageSection(category: Binding<EditableCategory>) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "doc.text.fill")
                    .foregroundColor(.green)
                
                TextField("عنوان القسم", text: category.title)
                    .font(.system(size: 20, weight: .bold))
                    .textFieldStyle(.plain)
                
                Spacer()
                
                Button {
                    category.wrappedValue.fields.append(EditableField())
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.green)
                        .font(.system(size: 20))
                }
            }
            
            Divider()
            
            if category.wrappedValue.fields.isEmpty {
                VStack(spacing: 12) {
                    Text("لا توجد مستندات")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                        .padding(.vertical, 8)
                    
                    Button {
                        category.wrappedValue.fields.append(EditableField())
                    } label: {
                        Label("إضافة مستند", systemImage: "plus.circle")
                            .font(.system(size: 14))
                    }
                }
            }
            
            ForEach(Array(category.wrappedValue.fields.enumerated()), id: \.element.id) { index, field in
                documentImageField(category: category, index: index)
            }
            
            if !category.wrappedValue.fields.isEmpty {
                Button {
                    category.wrappedValue.fields.append(EditableField())
                } label: {
                    Label("إضافة مستند آخر", systemImage: "plus.circle")
                        .font(.system(size: 14))
                }
                .padding(.top, 8)
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 4)
        )
        .sheet(isPresented: $showCamera) {
            Group {
                if UIImagePickerController.isSourceTypeAvailable(.camera) {
                    ImagePicker(selectedImage: $cameraImage, sourceType: .camera)
                } else {
                    VStack(spacing: 20) {
                        Text("الكاميرا غير متاحة")
                            .font(.title2)
                            .padding()
                        Button("إلغاء") {
                            showCamera = false
                        }
                    }
                }
            }
        }
        .onChange(of: cameraImage) { _, newImage in
            if let image = newImage, let fieldId = selectedFieldId {
                if let index = category.wrappedValue.fields.firstIndex(where: { $0.id == fieldId }) {
                    category.wrappedValue.fields[index].imageData = image.jpegData(compressionQuality: 0.8)
                }
                cameraImage = nil
                selectedFieldId = nil
            }
        }
        .photosPicker(isPresented: $showPhotoLibrary, selection: Binding(
            get: { documentImagePickers[selectedFieldId ?? UUID()] },
            set: { newValue in
                if let fieldId = selectedFieldId {
                    documentImagePickers[fieldId] = newValue
                }
            }
        ), matching: .images)
        .confirmationDialog("اختر مصدر الصورة", isPresented: $showImageSourcePicker, titleVisibility: .visible) {
            if UIImagePickerController.isSourceTypeAvailable(.camera) {
                Button("الكاميرا") {
                    showCamera = true
                }
            }
            Button("المعرض") {
                showPhotoLibrary = true
            }
            Button("إلغاء", role: .cancel) {}
        }
        .onChange(of: documentImagePickers) { _, newValue in
            Task {
                for (fieldId, pickerItem) in newValue {
                    if let data = try? await pickerItem.loadTransferable(type: Data.self) {
                        if let index = category.wrappedValue.fields.firstIndex(where: { $0.id == fieldId }) {
                            category.wrappedValue.fields[index].imageData = data
                        }
                        documentImagePickers.removeValue(forKey: fieldId)
                    }
                }
            }
        }
    }
    
    // MARK: - Document Image Field
    private func documentImageField(category: Binding<EditableCategory>, index: Int) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                TextField("اسم المستند", text: Binding(
                    get: { category.wrappedValue.fields[index].key },
                    set: { category.wrappedValue.fields[index].key = $0 }
                ))
                .textFieldStyle(.roundedBorder)
                
                Button {
                    category.wrappedValue.fields.remove(at: index)
                } label: {
                    Image(systemName: "trash.fill")
                        .foregroundColor(.red)
                        .font(.system(size: 16))
                }
            }
            
            // Image Display/Picker
            if let imageData = category.wrappedValue.fields[index].imageData,
               let uiImage = UIImage(data: imageData) {
                VStack(spacing: 8) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 200)
                        .cornerRadius(12)
                    
                    HStack(spacing: 12) {
                        Button {
                            selectedFieldId = category.wrappedValue.fields[index].id
                            showImageSourcePicker = true
                        } label: {
                            Label("تغيير الصورة", systemImage: "photo")
                                .font(.system(size: 14))
                        }
                        
                        Button {
                            category.wrappedValue.fields[index].imageData = nil
                        } label: {
                            Label("حذف", systemImage: "trash")
                                .font(.system(size: 14))
                                .foregroundColor(.red)
                        }
                    }
                }
            } else {
                Button {
                    selectedFieldId = category.wrappedValue.fields[index].id
                    showImageSourcePicker = true
                } label: {
                    VStack(spacing: 8) {
                        Image(systemName: "photo.badge.plus")
                            .font(.system(size: 40))
                            .foregroundColor(.blue)
                        Text("إضافة صورة المستند")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray6))
                    )
                }
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemGray6).opacity(0.3))
        )
    }
    
    // MARK: - Work/Service Records Section
    private var workServiceRecordsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "list.bullet.clipboard.fill")
                    .foregroundColor(.orange)
                
                Text("ملاحظات شخصية وأعماله بالدير والخدمة بالخارج")
                    .font(.system(size: 18, weight: .bold))
                    .fixedSize(horizontal: false, vertical: true)
                
                Spacer()
            }
            
            Divider()
            
            // Records List
            if workServiceRecords.isEmpty {
                VStack(spacing: 12) {
                    Text("لا توجد سجلات")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                        .padding(.vertical, 20)
                }
            } else {
                ForEach($workServiceRecords) { $record in
                    workServiceRecordCard(record: $record)
                }
            }
            
            // Add Record Button
            Button {
                workServiceRecords.append(EditableRecord())
            } label: {
                HStack {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 20))
                    
                    Text("إضافة سجل جديد")
                        .font(.system(size: 16, weight: .semibold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(
                            LinearGradient(
                                colors: [Color.orange, Color.orange.opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                )
            }
            .padding(.top, 8)
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 4)
        )
    }
    
    // MARK: - Work Service Record Card
    private func workServiceRecordCard(record: Binding<EditableRecord>) -> some View {
        let recordIndex = workServiceRecords.firstIndex(where: { $0.id == record.wrappedValue.id }) ?? 0
        
        return VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("السجل \(recordIndex + 1)")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.orange)
                
                Spacer()
                
                // Remove Button
                Button {
                    if let index = workServiceRecords.firstIndex(where: { $0.id == record.wrappedValue.id }) {
                        workServiceRecords.remove(at: index)
                    }
                } label: {
                    Image(systemName: "trash.fill")
                        .foregroundColor(.red)
                        .font(.system(size: 16))
                }
            }
            
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Text("*")
                        .foregroundColor(.red)
                    Text("العمل أو الخدمة")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                }
                
                HStack(spacing: 12) {
                    Image(systemName: "briefcase.fill")
                        .foregroundColor(.blue)
                        .frame(width: 20)
                    
                    TextField("أدخل العمل أو الخدمة", text: record.workOrService)
                        .textFieldStyle(.plain)
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemGray6))
                )
            }
            
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("من")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    HStack(spacing: 12) {
                        Image(systemName: "calendar.badge.plus")
                            .foregroundColor(.blue)
                            .frame(width: 20)
                        
                        TextField("من", text: record.dateFrom)
                            .textFieldStyle(.plain)
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray6))
                    )
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("إلى")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    HStack(spacing: 12) {
                        Image(systemName: "calendar.badge.minus")
                            .foregroundColor(.blue)
                            .frame(width: 20)
                        
                        TextField("إلى", text: record.dateTo)
                            .textFieldStyle(.plain)
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray6))
                    )
                }
            }
            
            // Notes field - larger text area
            VStack(alignment: .leading, spacing: 8) {
                Text("ملاحظات")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.secondary)
                
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "note.text")
                        .foregroundColor(.blue)
                        .frame(width: 20)
                        .padding(.top, 4)
                    
                    TextField("أدخل الملاحظات", text: record.notes, axis: .vertical)
                        .textFieldStyle(.plain)
                        .lineLimit(3...6)
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemGray6))
                )
            }
            
            if workServiceRecords.last?.id != record.wrappedValue.id {
                Divider()
                    .padding(.top, 8)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemGray6).opacity(0.5))
        )
    }

    // MARK: - Custom Categories Section
    private var customCategoriesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "square.and.pencil.circle.fill")
                    .foregroundColor(.teal)
                Text("أقسام مخصصة")
                    .font(.system(size: 18, weight: .bold))
                Spacer()
                Button {
                    customCategories.append(EditableCategory())
                } label: {
                    Label("إضافة قسم", systemImage: "plus.circle.fill")
                        .labelStyle(.titleAndIcon)
                }
            }
            Divider()

            if customCategories.isEmpty {
                Text("لا توجد أقسام مخصصة")
                    .foregroundColor(.secondary)
                    .padding(.vertical, 8)
            }

            ForEach($customCategories) { $category in
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        TextField("عنوان القسم", text: $category.title)
                            .textFieldStyle(.roundedBorder)
                        Spacer()
                        Button {
                            if let idx = customCategories.firstIndex(where: { $0.id == category.id }) {
                                customCategories.remove(at: idx)
                            }
                        } label: {
                            Image(systemName: "trash.fill")
                                .foregroundColor(.red)
                        }
                    }

                    // Fields
                    ForEach($category.fields) { $field in
                        HStack(spacing: 8) {
                            TextField("العنوان", text: $field.key)
                                .textFieldStyle(.roundedBorder)
                            TextField("القيمة", text: $field.value)
                                .textFieldStyle(.roundedBorder)
                            Button {
                                if let fIdx = category.fields.firstIndex(where: { $0.id == field.id }),
                                   let cIdx = customCategories.firstIndex(where: { $0.id == category.id }) {
                                    customCategories[cIdx].fields.remove(at: fIdx)
                                }
                            } label: {
                                Image(systemName: "minus.circle.fill")
                                    .foregroundColor(.red)
                            }
                        }
                    }

                    Button {
                        if let idx = customCategories.firstIndex(where: { $0.id == category.id }) {
                            customCategories[idx].fields.append(EditableField())
                        }
                    } label: {
                        Label("إضافة حقل", systemImage: "plus.circle")
                    }
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemGray6))
                )
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 4)
        )
    }
    
    // MARK: - Save Father
    private func saveFather() {
        // Convert editable records to WorkServiceRecord
        let convertedRecords: [WorkServiceRecord] = workServiceRecords
            .filter { !$0.workOrService.isEmpty } // Only include records with work/service filled
            .map { editable in
                WorkServiceRecord(
                    workOrService: editable.workOrService,
                    dateFrom: editable.dateFrom.isEmpty ? nil : editable.dateFrom,
                    dateTo: editable.dateTo.isEmpty ? nil : editable.dateTo,
                    notes: editable.notes.isEmpty ? nil : editable.notes
                )
            }
        
        // Convert standard sections to fixed fields (for backward compatibility)
        // Map Personal Info fields
        var titleValue: String? = nil
        var nameAtBirthValue: String? = nil
        var nationalIDValue: String? = nil
        var dateOfBirthValue: String? = nil
        var placeOfBirthValue: String? = nil
        var educationalQualificationValue: String? = nil
        var militaryServiceStatusValue: String? = nil
        var professionBeforeMonasticismValue: String? = nil
        
        for field in personalInfoCategory.fields {
            if !field.key.isEmpty && !field.value.isEmpty {
                switch field.key {
                case "الراهب القمص": titleValue = field.value
                case "الاسم بالميلاد": nameAtBirthValue = field.value
                case "رقم قومي": nationalIDValue = field.value
                case "تاريخ الميلاد": dateOfBirthValue = field.value
                case "محل الميلاد": placeOfBirthValue = field.value
                case "المؤهل الدراسي": educationalQualificationValue = field.value
                case "موقف التجنيد": militaryServiceStatusValue = field.value
                case "الوظيفة قبل الرهبنة": professionBeforeMonasticismValue = field.value
                default: break
                }
            }
        }
        
        // Map Monastic Life fields
        var dateOfJoiningMonasteryValue: String? = nil
        var dateOfWhiteGalabiyaValue: String? = nil
        var nameDuringProbationValue: String? = nil
        var dateOfMonasticOrdinationValue: String? = nil
        var dateOfPriesthoodOrdinationValue: String? = nil
        var dateOfHegumenOrdinationValue: String? = nil
        var confessionFatherValue: String? = nil
        var dateOfDemiseValue: String? = nil
        
        for field in monasticLifeCategory.fields {
            if !field.key.isEmpty && !field.value.isEmpty {
                switch field.key {
                case "تاريخ الالتحاق بالدير": dateOfJoiningMonasteryValue = field.value
                case "تاريخ ارتداء الجلباب الابيض": dateOfWhiteGalabiyaValue = field.value
                case "الاسم في فترة الاختبار": nameDuringProbationValue = field.value
                case "تاريخ الرهبنة": dateOfMonasticOrdinationValue = field.value
                case "تاريخ القسيسية": dateOfPriesthoodOrdinationValue = field.value
                case "تاريخ القمصية": dateOfHegumenOrdinationValue = field.value
                case "أب الاعتراف": confessionFatherValue = field.value
                case "تاريخ النياحة": dateOfDemiseValue = field.value
                default: break
                }
            }
        }
        
        // Map Documents fields - Documents are now images, so we skip the old fixed fields
        var theologicalStudiesCertificateValue: String? = nil
        var drivingLicenseValue: String? = nil
        var passportValue: String? = nil
        
        // Convert standard sections to custom categories (for display)
        var allCustomCategories: [FatherCategory] = []
        
        // Add standard sections as custom categories if they have fields
        if !personalInfoCategory.fields.filter({ !$0.key.isEmpty && !$0.value.isEmpty }).isEmpty {
            allCustomCategories.append(FatherCategory(
                title: personalInfoCategory.title,
                fields: personalInfoCategory.fields
                    .filter { !$0.key.isEmpty && !$0.value.isEmpty }
                    .map { FatherField(key: $0.key, value: $0.value) }
            ))
        }
        
        if !monasticLifeCategory.fields.filter({ !$0.key.isEmpty && !$0.value.isEmpty }).isEmpty {
            allCustomCategories.append(FatherCategory(
                title: monasticLifeCategory.title,
                fields: monasticLifeCategory.fields
                    .filter { !$0.key.isEmpty && !$0.value.isEmpty }
                    .map { FatherField(key: $0.key, value: $0.value) }
            ))
        }
        
        // Documents category - check for images or non-empty keys
        if !documentsCategory.fields.filter({ !$0.key.isEmpty && ($0.imageData != nil || !$0.value.isEmpty) }).isEmpty {
            allCustomCategories.append(FatherCategory(
                title: documentsCategory.title,
                fields: documentsCategory.fields
                    .filter { !$0.key.isEmpty && ($0.imageData != nil || !$0.value.isEmpty) }
                    .map { FatherField(key: $0.key, value: $0.value, imageData: $0.imageData) }
            ))
        }
        
        // Add additional custom categories
        let additionalCustomCategories: [FatherCategory] = customCategories
            .filter { !$0.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && 
                      $0.title != "البيانات الشخصية" && 
                      $0.title != "حياة الرهبنة" && 
                      $0.title != "المستندات" }
            .map { cat in
                FatherCategory(
                    title: cat.title,
                    fields: cat.fields
                        .filter { !$0.key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !$0.value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
                        .map { FatherField(key: $0.key, value: $0.value) }
                )
            }
        
        allCustomCategories.append(contentsOf: additionalCustomCategories)

        let newFather = Father(
            name: name,
            profileImageData: profileImageData,
            title: titleValue,
            nameAtBirth: nameAtBirthValue,
            nationalID: nationalIDValue,
            dateOfBirth: dateOfBirthValue,
            placeOfBirth: placeOfBirthValue,
            educationalQualification: educationalQualificationValue,
            militaryServiceStatus: militaryServiceStatusValue,
            professionBeforeMonasticism: professionBeforeMonasticismValue,
            dateOfJoiningMonastery: dateOfJoiningMonasteryValue,
            dateOfWhiteGalabiya: dateOfWhiteGalabiyaValue,
            nameDuringProbation: nameDuringProbationValue,
            dateOfMonasticOrdination: dateOfMonasticOrdinationValue,
            dateOfPriesthoodOrdination: dateOfPriesthoodOrdinationValue,
            dateOfHegumenOrdination: dateOfHegumenOrdinationValue,
            confessionFather: confessionFatherValue,
            theologicalStudiesCertificate: theologicalStudiesCertificateValue,
            drivingLicense: drivingLicenseValue,
            passport: passportValue,
            dateOfDemise: dateOfDemiseValue,
            workAndServiceRecords: convertedRecords.isEmpty ? nil : convertedRecords,
            customCategories: allCustomCategories.isEmpty ? nil : allCustomCategories
        )
        
        onAdd(newFather)
        dismiss()
    }
}

// MARK: - Preview
@available(iOS 17.0, *)
#Preview {
    AddFatherView { father in
        print("Added: \(father.name)")
    }
}

