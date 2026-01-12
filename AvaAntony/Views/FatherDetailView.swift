//
//  FatherDetailView.swift
//  AvaAntony
//
//  Created by Kerolos Magdy on 01/11/2025.
//

import SwiftUI
import UIKit
import PDFKit

@available(iOS 17.0, *)
struct FatherDetailView: View {
    let father: Father
    var onUpdate: ((Father) -> Void)?
    
    @State private var showEditView = false
    @State private var pdfURL: URL?
    
    // Wrapper for URL to make it Identifiable
    struct IdentifiableURL: Identifiable {
        let id = UUID()
        let url: URL
    }
    @State private var shareablePDF: IdentifiableURL?
    
    init(father: Father, onUpdate: ((Father) -> Void)? = nil) {
        self.father = father
        self.onUpdate = onUpdate
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Header with gradient
                headerView
                
                // Content
                contentView
            }
        }
        .ignoresSafeArea(edges: .top)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                HStack(spacing: 16) {
                    // Print/PDF Button
                    Button {
                        generatePDF()
                    } label: {
                        Image(systemName: "printer.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.blue)
                    }
                    
                    // Edit Button
                    Button {
                        showEditView = true
                    } label: {
                        Image(systemName: "pencil.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.blue)
                    }
                }
            }
        }
        .sheet(item: $shareablePDF) { identifiableURL in
            ShareSheet(items: [identifiableURL.url])
        }
        .sheet(isPresented: $showEditView) {
            if let onUpdate = onUpdate {
                EditFatherView(father: father, onUpdate: onUpdate)
            }
        }
    }
    
    // MARK: - Header View
    private var headerView: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color.blue.opacity(0.6),
                    Color.purple.opacity(0.6)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            VStack(spacing: 16) {
                // Profile Image or Icon
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.2))
                        .frame(width: 100, height: 100)
                    
                    if let imageData = father.profileImageData,
                       let uiImage = UIImage(data: imageData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 100, height: 100)
                            .clipShape(Circle())
                            .overlay(
                                Circle()
                                    .stroke(Color.white.opacity(0.3), lineWidth: 2)
                            )
                    } else {
                        Image(systemName: "person.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.white)
                    }
                }
                
                Text(father.name)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
            }
            .padding(.vertical, 40)
        }
        .frame(height: 220)
    }
    
    // MARK: - Content View
    private var contentView: some View {
        VStack(spacing: 24) {
            // Personal Information Card
            personalInfoCard
            
            // Monastic Life Card
            monasticLifeCard
            
            // Documents Card
            documentsCard
            
            // Work and Service Records Card
            if let records = father.workAndServiceRecords, !records.isEmpty {
                workServiceCard(records: records)
            }

            // Custom Categories - exclude standard sections to avoid duplication
            // Standard sections are already displayed above
            if let categories = father.customCategories, !categories.isEmpty {
                let filteredCategories = categories.filter { category in
                    category.title != "البيانات الشخصية" &&
                    category.title != "حياة الرهبنة" &&
                    category.title != "المستندات"
                }
                if !filteredCategories.isEmpty {
                    ForEach(filteredCategories) { category in
                        customCategoryCard(category)
                    }
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 40)
    }
    
    // MARK: - Personal Information Card
    private var personalInfoCard: some View {
        // Check if personal info exists in customCategories (may have additional fields)
        if let categories = father.customCategories,
           let personalCat = categories.first(where: { $0.title == "البيانات الشخصية" }),
           !personalCat.fields.isEmpty {
            // Display from customCategories (includes any additional fields)
            return AnyView(personalInfoCardFromCategory(category: personalCat))
        } else {
            // Fallback to fixed fields (backward compatibility)
            return AnyView(personalInfoCardFromFixedFields)
        }
    }
    
    private var personalInfoCardFromFixedFields: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Section Title
            HStack {
                Image(systemName: "person.text.rectangle.fill")
                    .foregroundColor(.blue)
                
                Text("البيانات الشخصية")
                    .font(.system(size: 20, weight: .bold))
            }
            
            Divider()
            
            // Name
            if !father.name.isEmpty {
                infoRow(
                    title: "الاسم",
                    value: father.name,
                    icon: "person.fill"
                )
            }
            
            // Title
            if let title = father.title {
                infoRow(
                    title: "الراهب القمص",
                    value: title,
                    icon: "person.badge.shield.checkmark.fill"
                )
            }
            
            // Name at Birth
            if let nameAtBirth = father.nameAtBirth {
                infoRow(
                    title: "الاسم بالميلاد",
                    value: nameAtBirth,
                    icon: "person.crop.circle"
                )
            }
            
            // National ID
            if let nationalID = father.nationalID {
                infoRow(
                    title: "رقم قومي",
                    value: nationalID,
                    icon: "creditcard.fill"
                )
            }
            
            // Date of Birth
            if let dateOfBirth = father.dateOfBirth {
                infoRow(
                    title: "تاريخ الميلاد",
                    value: dateOfBirth,
                    icon: "calendar"
                )
            }
            
            // Place of Birth
            if let placeOfBirth = father.placeOfBirth {
                infoRow(
                    title: "محل الميلاد",
                    value: placeOfBirth,
                    icon: "mappin.circle.fill"
                )
            }
            
            // Educational Qualification
            if let qualification = father.educationalQualification {
                infoRow(
                    title: "المؤهل الدراسي",
                    value: qualification,
                    icon: "graduationcap.fill"
                )
            }
            
            // Military Service Status
            if let militaryStatus = father.militaryServiceStatus {
                infoRow(
                    title: "موقف التجنيد",
                    value: militaryStatus,
                    icon: "shield.fill"
                )
            }
            
            // Profession Before Monasticism
            if let profession = father.professionBeforeMonasticism {
                infoRow(
                    title: "الوظيفة قبل الرهبنة",
                    value: profession,
                    icon: "briefcase.fill"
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
    
    private func personalInfoCardFromCategory(category: FatherCategory) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            // Section Title
            HStack {
                Image(systemName: "person.text.rectangle.fill")
                    .foregroundColor(.blue)
                
                Text("البيانات الشخصية")
                    .font(.system(size: 20, weight: .bold))
            }
            
            Divider()
            
            // Name (always show from father.name)
            if !father.name.isEmpty {
                infoRow(
                    title: "الاسم",
                    value: father.name,
                    icon: "person.fill"
                )
            }
            
            // Display all fields from category
            ForEach(category.fields) { field in
                if !field.value.isEmpty || field.imageData != nil {
                    infoRow(
                        title: field.key,
                        value: field.value,
                        icon: "doc.text"
                    )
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
    
    // MARK: - Monastic Life Card
    private var monasticLifeCard: some View {
        // Check if monastic life exists in customCategories (may have additional fields)
        if let categories = father.customCategories,
           let monasticCat = categories.first(where: { $0.title == "حياة الرهبنة" }),
           !monasticCat.fields.isEmpty {
            // Display from customCategories (includes any additional fields)
            return AnyView(monasticLifeCardFromCategory(category: monasticCat))
        } else {
            // Fallback to fixed fields (backward compatibility)
            return AnyView(monasticLifeCardFromFixedFields)
        }
    }
    
    private var monasticLifeCardFromFixedFields: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Section Title
            HStack {
                Image(systemName: "building.columns.fill")
                    .foregroundColor(.purple)
                
                Text("حياة الرهبنة")
                    .font(.system(size: 20, weight: .bold))
            }
            
            Divider()
            
            // Date of Joining Monastery
            if let date = father.dateOfJoiningMonastery {
                infoRow(
                    title: "تاريخ الالتحاق بالدير",
                    value: date,
                    icon: "calendar.badge.plus"
                )
            }
            
            // Date of White Galabiya
            if let date = father.dateOfWhiteGalabiya {
                infoRow(
                    title: "تاريخ ارتداء الجلباب الابيض",
                    value: date,
                    icon: "tshirt.fill"
                )
            }
            
            // Name During Probation
            if let name = father.nameDuringProbation {
                infoRow(
                    title: "الاسم في فترة الاختبار",
                    value: name,
                    icon: "person.fill.questionmark"
                )
            }
            
            // Date of Monastic Ordination
            if let date = father.dateOfMonasticOrdination {
                infoRow(
                    title: "تاريخ الرهبنة",
                    value: date,
                    icon: "star.fill"
                )
            }
            
            // Date of Priesthood Ordination
            if let date = father.dateOfPriesthoodOrdination {
                infoRow(
                    title: "تاريخ القسيسية",
                    value: date,
                    icon: "hands.sparkles.fill"
                )
            }
            
            // Date of Hegumen Ordination
            if let date = father.dateOfHegumenOrdination {
                infoRow(
                    title: "تاريخ القمصية",
                    value: date,
                    icon: "crown.fill"
                )
            }
            
            // Confession Father
            if let confessionFather = father.confessionFather {
                infoRow(
                    title: "أب الاعتراف",
                    value: confessionFather,
                    icon: "heart.fill"
                )
            }
            
            // Date of Demise
            if let dateOfDemise = father.dateOfDemise {
                infoRow(
                    title: "تاريخ النياحة",
                    value: dateOfDemise,
                    icon: "cross.fill"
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
    
    private func monasticLifeCardFromCategory(category: FatherCategory) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            // Section Title
            HStack {
                Image(systemName: "building.columns.fill")
                    .foregroundColor(.purple)
                
                Text("حياة الرهبنة")
                    .font(.system(size: 20, weight: .bold))
            }
            
            Divider()
            
            // Display all fields from category
            ForEach(category.fields) { field in
                if !field.value.isEmpty || field.imageData != nil {
                    infoRow(
                        title: field.key,
                        value: field.value,
                        icon: "doc.text"
                    )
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
    
    // MARK: - Documents Card
    private var documentsCard: some View {
        // Check if documents are in customCategories (with images)
        if let categories = father.customCategories,
           let documentsCat = categories.first(where: { $0.title == "المستندات" }),
           !documentsCat.fields.isEmpty {
            // Display documents with images from customCategories
            return AnyView(documentsImageCard(category: documentsCat))
        } else {
            // Fallback to old fixed fields (backward compatibility)
            return AnyView(documentsTextCard)
        }
    }
    
    // MARK: - Documents Image Card
    private func documentsImageCard(category: FatherCategory) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            // Section Title
            HStack {
                Image(systemName: "doc.text.fill")
                    .foregroundColor(.green)
                
                Text("المستندات")
                    .font(.system(size: 20, weight: .bold))
            }
            
            Divider()
            
            ForEach(category.fields) { field in
                documentImageRow(field: field)
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 4)
        )
    }
    
    // MARK: - Documents Text Card (Backward Compatibility)
    private var documentsTextCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Section Title
            HStack {
                Image(systemName: "doc.text.fill")
                    .foregroundColor(.green)
                
                Text("المستندات")
                    .font(.system(size: 20, weight: .bold))
            }
            
            Divider()
            
            // Theological Studies Certificate
            if let certificate = father.theologicalStudiesCertificate {
                infoRow(
                    title: "شهادة دراسات لاهوتية",
                    value: certificate,
                    icon: "doc.badge.plus"
                )
            }
            
            // Driving License
            if let license = father.drivingLicense {
                infoRow(
                    title: "رخصة قيادة",
                    value: license,
                    icon: "car.fill"
                )
            }
            
            // Passport
            if let passport = father.passport {
                infoRow(
                    title: "جواز سفر",
                    value: passport,
                    icon: "airplane.departure"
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
    
    // MARK: - Document Image Row
    private func documentImageRow(field: FatherField) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(field.key)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.primary)
            
            if let imageData = field.imageData,
               let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 300)
                    .cornerRadius(12)
                    .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
            } else if !field.value.isEmpty {
                // Fallback to text if no image but has value
                Text(field.value)
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
            }
        }
    }
    
    // MARK: - Work and Service Card
    private func workServiceCard(records: [WorkServiceRecord]) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            // Section Title
            HStack {
                Image(systemName: "list.bullet.clipboard.fill")
                    .foregroundColor(.orange)
                
                Text("ملاحظات شخصية وأعماله بالدير والخدمة بالخارج")
                    .font(.system(size: 18, weight: .bold))
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            Divider()
            
            // Records List
            ForEach(Array(records.enumerated()), id: \.element.id) { index, record in
                VStack(alignment: .leading, spacing: 12) {
                    // Record Header
                    HStack {
                        Text("السجل \(index + 1)")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.orange)
                        
                        Spacer()
                    }
                    
                    // Work or Service
                    HStack(alignment: .top, spacing: 12) {
                        Text("العمل أو الخدمة:")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.secondary)
                            .frame(width: 100, alignment: .trailing)
                        
                        Text(record.workOrService)
                            .font(.system(size: 15))
                            .foregroundColor(.primary)
                        
                        Spacer()
                    }
                    
                    // Dates
                    HStack(spacing: 20) {
                        if let dateFrom = record.dateFrom {
                            HStack(spacing: 8) {
                                Text("من:")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.secondary)
                                Text(dateFrom)
                                    .font(.system(size: 14))
                                    .foregroundColor(.primary)
                            }
                        }
                        
                        if let dateTo = record.dateTo {
                            HStack(spacing: 8) {
                                Text("إلى:")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.secondary)
                                Text(dateTo)
                                    .font(.system(size: 14))
                                    .foregroundColor(.primary)
                            }
                        }
                    }
                    
                    // Notes
                    if let notes = record.notes, !notes.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("ملاحظات:")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.secondary)
                            
                            Text(notes)
                                .font(.system(size: 14))
                                .foregroundColor(.primary)
                        }
                    }
                    
                    // Separator (except for last item)
                    if index < records.count - 1 {
                        Divider()
                            .padding(.vertical, 8)
                    }
                }
                .padding(.vertical, 8)
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 4)
        )
    }

    // MARK: - Custom Category Card
    private func customCategoryCard(_ category: FatherCategory) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            // Section Title
            HStack {
                Image(systemName: "square.and.pencil.circle.fill")
                    .foregroundColor(.teal)
                
                Text(category.title)
                    .font(.system(size: 20, weight: .bold))
            }
            
            Divider()
            
            ForEach(category.fields) { field in
                // Check if field has image (for documents) or is text
                if let imageData = field.imageData,
                   let uiImage = UIImage(data: imageData) {
                    // Display image field
                    VStack(alignment: .leading, spacing: 12) {
                        Text(field.key)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)
                        
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 300)
                            .cornerRadius(12)
                            .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                    }
                } else {
                    // Display text field
                    HStack(alignment: .top, spacing: 16) {
                        // Icon placeholder
                        ZStack {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.teal.opacity(0.1))
                                .frame(width: 44, height: 44)
                            Image(systemName: "text.alignright")
                                .foregroundColor(.teal)
                        }
                        
                        VStack(alignment: .leading, spacing: 6) {
                            Text(field.key)
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(field.value)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.primary)
                        }
                        Spacer()
                    }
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
    
    // MARK: - Info Row
    private func infoRow(title: String, value: String, icon: String) -> some View {
        HStack(alignment: .top, spacing: 16) {
            // Icon
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.blue.opacity(0.1))
                    .frame(width: 44, height: 44)
                
                Image(systemName: icon)
                    .foregroundColor(.blue)
                    .font(.system(size: 18))
            }
            
            // Content
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(value)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.primary)
            }
            
            Spacer()
        }
    }
    
    // MARK: - PDF Generation
    private func generatePDF() {
        let pdfMetaData = [
            kCGPDFContextCreator: "AvaAntony App",
            kCGPDFContextAuthor: father.name,
            kCGPDFContextTitle: "بيانات \(father.name)"
        ]
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]
        
        let pageWidth = 8.5 * 72.0 // A4 width in points
        let pageHeight = 11 * 72.0 // A4 height in points
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        
        let data = renderer.pdfData { context in
            renderPDFContent(context: context, pageWidth: pageWidth, pageHeight: pageHeight)
        }
        
        // Save PDF to temporary directory
        let tempDir = FileManager.default.temporaryDirectory
        let fileName = "\(father.name.replacingOccurrences(of: " ", with: "_")).pdf"
        let fileURL = tempDir.appendingPathComponent(fileName)
        
        do {
            try data.write(to: fileURL)
            shareablePDF = IdentifiableURL(url: fileURL)
        } catch {
            print("Error saving PDF: \(error)")
        }
    }
    
    private func renderPDFContent(context: UIGraphicsPDFRendererContext, pageWidth: CGFloat, pageHeight: CGFloat) {
        context.beginPage()
        
        var yPosition: CGFloat = 60
        let margin: CGFloat = 40
        let contentWidth = pageWidth - (margin * 2)
        
        // Title
        let titleAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.boldSystemFont(ofSize: 24),
            .foregroundColor: UIColor.label
        ]
        let title = "بيانات \(father.name)"
        let titleSize = title.size(withAttributes: titleAttributes)
        title.draw(at: CGPoint(x: margin, y: yPosition), withAttributes: titleAttributes)
        yPosition += titleSize.height + 30
        
        // Profile Image (if available)
        if let imageData = father.profileImageData,
           let image = UIImage(data: imageData) {
            let imageSize = CGSize(width: 100, height: 100)
            let imageRect = CGRect(x: margin, y: yPosition, width: imageSize.width, height: imageSize.height)
            image.draw(in: imageRect)
            yPosition += imageSize.height + 20
        }
        
        // Personal Information Section
        yPosition = addSection(
            to: context,
            title: "البيانات الشخصية",
            yPosition: yPosition,
            margin: margin,
            contentWidth: contentWidth,
            fields: getPersonalInfoFields(),
            pageHeight: pageHeight
        )
        
        // Monastic Life Section
        yPosition = addSection(
            to: context,
            title: "حياة الرهبنة",
            yPosition: yPosition,
            margin: margin,
            contentWidth: contentWidth,
            fields: getMonasticLifeFields(),
            pageHeight: pageHeight
        )
        
        // Documents Section
        yPosition = addSection(
            to: context,
            title: "المستندات",
            yPosition: yPosition,
            margin: margin,
            contentWidth: contentWidth,
            fields: getDocumentsFields(),
            isDocuments: true,
            pageHeight: pageHeight
        )
        
        // Work and Service Records
        if let records = father.workAndServiceRecords, !records.isEmpty {
            yPosition = addWorkRecordsSection(
                to: context,
                title: "ملاحظات شخصية وأعماله بالدير والخدمة بالخارج",
                records: records,
                yPosition: yPosition,
                margin: margin,
                contentWidth: contentWidth,
                pageHeight: pageHeight
            )
        }
        
        // Custom Categories
        if let categories = father.customCategories, !categories.isEmpty {
            let filteredCategories = categories.filter { category in
                category.title != "البيانات الشخصية" &&
                category.title != "حياة الرهبنة" &&
                category.title != "المستندات"
            }
            
            for category in filteredCategories {
                yPosition = addSection(
                    to: context,
                    title: category.title,
                    yPosition: yPosition,
                    margin: margin,
                    contentWidth: contentWidth,
                    fields: category.fields.map { ($0.key, $0.value, $0.imageData) },
                    pageHeight: pageHeight
                )
            }
        }
    }
    
    private func getPersonalInfoFields() -> [(String, String, Data?)] {
        var fields: [(String, String, Data?)] = []
        
        if let categories = father.customCategories,
           let personalCat = categories.first(where: { $0.title == "البيانات الشخصية" }) {
            fields = personalCat.fields.map { ($0.key, $0.value, $0.imageData) }
        } else {
            if let title = father.title { fields.append(("الراهب القمص", title, nil)) }
            if let nameAtBirth = father.nameAtBirth { fields.append(("الاسم بالميلاد", nameAtBirth, nil)) }
            if let nationalID = father.nationalID { fields.append(("رقم قومي", nationalID, nil)) }
            if let dateOfBirth = father.dateOfBirth { fields.append(("تاريخ الميلاد", dateOfBirth, nil)) }
            if let placeOfBirth = father.placeOfBirth { fields.append(("محل الميلاد", placeOfBirth, nil)) }
            if let qualification = father.educationalQualification { fields.append(("المؤهل الدراسي", qualification, nil)) }
            if let militaryStatus = father.militaryServiceStatus { fields.append(("موقف التجنيد", militaryStatus, nil)) }
            if let profession = father.professionBeforeMonasticism { fields.append(("الوظيفة قبل الرهبنة", profession, nil)) }
        }
        
        return fields
    }
    
    private func getMonasticLifeFields() -> [(String, String, Data?)] {
        var fields: [(String, String, Data?)] = []
        
        if let categories = father.customCategories,
           let monasticCat = categories.first(where: { $0.title == "حياة الرهبنة" }) {
            fields = monasticCat.fields.map { ($0.key, $0.value, $0.imageData) }
        } else {
            if let date = father.dateOfJoiningMonastery { fields.append(("تاريخ الالتحاق بالدير", date, nil)) }
            if let date = father.dateOfWhiteGalabiya { fields.append(("تاريخ ارتداء الجلباب الابيض", date, nil)) }
            if let name = father.nameDuringProbation { fields.append(("الاسم في فترة الاختبار", name, nil)) }
            if let date = father.dateOfMonasticOrdination { fields.append(("تاريخ الرهبنة", date, nil)) }
            if let date = father.dateOfPriesthoodOrdination { fields.append(("تاريخ القسيسية", date, nil)) }
            if let date = father.dateOfHegumenOrdination { fields.append(("تاريخ القمصية", date, nil)) }
            if let confessionFather = father.confessionFather { fields.append(("أب الاعتراف", confessionFather, nil)) }
            if let dateOfDemise = father.dateOfDemise { fields.append(("تاريخ النياحة", dateOfDemise, nil)) }
        }
        
        return fields
    }
    
    private func getDocumentsFields() -> [(String, String, Data?)] {
        if let categories = father.customCategories,
           let documentsCat = categories.first(where: { $0.title == "المستندات" }) {
            return documentsCat.fields.map { ($0.key, $0.value, $0.imageData) }
        } else {
            var fields: [(String, String, Data?)] = []
            if let cert = father.theologicalStudiesCertificate { fields.append(("شهادة دراسات لاهوتية", cert, nil)) }
            if let license = father.drivingLicense { fields.append(("رخصة قيادة", license, nil)) }
            if let passport = father.passport { fields.append(("جواز سفر", passport, nil)) }
            return fields
        }
    }
    
    private func addSection(
        to context: UIGraphicsPDFRendererContext,
        title: String,
        yPosition: CGFloat,
        margin: CGFloat,
        contentWidth: CGFloat,
        fields: [(String, String, Data?)],
        isDocuments: Bool = false,
        pageHeight: CGFloat
    ) -> CGFloat {
        var currentY = yPosition
        
        // Check if we need a new page
        if currentY > pageHeight - 100 {
            context.beginPage()
            currentY = 60
        }
        
        // Section Title
        let titleAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.boldSystemFont(ofSize: 18),
            .foregroundColor: UIColor.label
        ]
        let titleSize = title.size(withAttributes: titleAttributes)
        title.draw(at: CGPoint(x: margin, y: currentY), withAttributes: titleAttributes)
        currentY += titleSize.height + 15
        
        // Draw line
        context.cgContext.setStrokeColor(UIColor.separator.cgColor)
        context.cgContext.setLineWidth(1.0)
        context.cgContext.move(to: CGPoint(x: margin, y: currentY))
        context.cgContext.addLine(to: CGPoint(x: margin + contentWidth, y: currentY))
        context.cgContext.strokePath()
        currentY += 20
        
        // Fields
        for (key, value, imageData) in fields {
            // Check if we need a new page
            if currentY > pageHeight - 80 {
                context.beginPage()
                currentY = 60
            }
            
            if isDocuments, let imageData = imageData, let image = UIImage(data: imageData) {
                // Document Image
                let labelAttributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.boldSystemFont(ofSize: 14),
                    .foregroundColor: UIColor.label
                ]
                key.draw(at: CGPoint(x: margin, y: currentY), withAttributes: labelAttributes)
                currentY += 20
                
                let imageHeight: CGFloat = min(200, image.size.height * (contentWidth / image.size.width))
                let imageRect = CGRect(x: margin, y: currentY, width: contentWidth, height: imageHeight)
                image.draw(in: imageRect)
                currentY += imageHeight + 20
            } else if !value.isEmpty {
                // Text Field
                let labelAttributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 12),
                    .foregroundColor: UIColor.secondaryLabel
                ]
                let valueAttributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 14),
                    .foregroundColor: UIColor.label
                ]
                
                key.draw(at: CGPoint(x: margin, y: currentY), withAttributes: labelAttributes)
                currentY += 16
                
                // Handle long text by wrapping
                let valueRect = CGRect(x: margin, y: currentY, width: contentWidth, height: CGFloat.greatestFiniteMagnitude)
                let boundingRect = value.boundingRect(
                    with: CGSize(width: contentWidth, height: CGFloat.greatestFiniteMagnitude),
                    options: [.usesLineFragmentOrigin, .usesFontLeading],
                    attributes: valueAttributes,
                    context: nil
                )
                let textRect = CGRect(x: margin, y: currentY, width: contentWidth, height: ceil(boundingRect.height))
                value.draw(in: textRect, withAttributes: valueAttributes)
                currentY += ceil(boundingRect.height) + 15
            }
        }
        
        return currentY + 20
    }
    
    private func addWorkRecordsSection(
        to context: UIGraphicsPDFRendererContext,
        title: String,
        records: [WorkServiceRecord],
        yPosition: CGFloat,
        margin: CGFloat,
        contentWidth: CGFloat,
        pageHeight: CGFloat
    ) -> CGFloat {
        var currentY = yPosition
        
        // Check if we need a new page
        if currentY > pageHeight - 100 {
            context.beginPage()
            currentY = 60
        }
        
        // Section Title
        let titleAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.boldSystemFont(ofSize: 18),
            .foregroundColor: UIColor.label
        ]
        let titleSize = title.size(withAttributes: titleAttributes)
        title.draw(at: CGPoint(x: margin, y: currentY), withAttributes: titleAttributes)
        currentY += titleSize.height + 15
        
        // Draw line
        context.cgContext.setStrokeColor(UIColor.separator.cgColor)
        context.cgContext.setLineWidth(1.0)
        context.cgContext.move(to: CGPoint(x: margin, y: currentY))
        context.cgContext.addLine(to: CGPoint(x: margin + contentWidth, y: currentY))
        context.cgContext.strokePath()
        currentY += 20
        
        // Records
        for (index, record) in records.enumerated() {
            // Check if we need a new page
            if currentY > pageHeight - 120 {
                context.beginPage()
                currentY = 60
            }
            
            let recordTitleAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 14),
                .foregroundColor: UIColor.label
            ]
            let recordTitle = "السجل \(index + 1)"
            recordTitle.draw(at: CGPoint(x: margin, y: currentY), withAttributes: recordTitleAttributes)
            currentY += 20
            
            let fieldAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 12),
                .foregroundColor: UIColor.secondaryLabel
            ]
            let valueAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 14),
                .foregroundColor: UIColor.label
            ]
            
            // Work/Service
            "العمل أو الخدمة:".draw(at: CGPoint(x: margin + 10, y: currentY), withAttributes: fieldAttributes)
            currentY += 16
            record.workOrService.draw(at: CGPoint(x: margin + 10, y: currentY), withAttributes: valueAttributes)
            currentY += 20
            
            // Dates
            if let dateFrom = record.dateFrom {
                "من: \(dateFrom)".draw(at: CGPoint(x: margin + 10, y: currentY), withAttributes: valueAttributes)
                currentY += 18
            }
            if let dateTo = record.dateTo {
                "إلى: \(dateTo)".draw(at: CGPoint(x: margin + 10, y: currentY), withAttributes: valueAttributes)
                currentY += 18
            }
            
            // Notes
            if let notes = record.notes, !notes.isEmpty {
                "ملاحظات:".draw(at: CGPoint(x: margin + 10, y: currentY), withAttributes: fieldAttributes)
                currentY += 16
                let notesBoundingRect = notes.boundingRect(
                    with: CGSize(width: contentWidth - 20, height: CGFloat.greatestFiniteMagnitude),
                    options: [.usesLineFragmentOrigin, .usesFontLeading],
                    attributes: valueAttributes,
                    context: nil
                )
                let notesRect = CGRect(x: margin + 10, y: currentY, width: contentWidth - 20, height: ceil(notesBoundingRect.height))
                notes.draw(in: notesRect, withAttributes: valueAttributes)
                currentY += ceil(notesBoundingRect.height) + 15
            }
            
            currentY += 10
        }
        
        return currentY + 20
    }
}

// MARK: - Share Sheet
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    @Environment(\.dismiss) var dismiss
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        
        // iPad support
        if UIDevice.current.userInterfaceIdiom == .pad {
            if let popover = controller.popoverPresentationController {
                if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                   let window = windowScene.windows.first,
                   let rootViewController = window.rootViewController {
                    popover.sourceView = rootViewController.view
                    popover.sourceRect = CGRect(x: rootViewController.view.bounds.midX, y: rootViewController.view.bounds.midY, width: 0, height: 0)
                    popover.permittedArrowDirections = []
                }
            }
        }
        
        // Completion handler
        controller.completionWithItemsHandler = { _, completed, _, _ in
            if completed {
                Task { @MainActor in
                    dismiss()
                }
            } else {
                Task { @MainActor in
                    dismiss()
                }
            }
        }
        
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - Preview
@available(iOS 17.0, *)
#Preview {
    NavigationStack {
        FatherDetailView(
            father: Father(
                name: "ابونا انطونيوس",
                title: "الراهب القمص",
                nameAtBirth: "مثال الاسم بالميلاد",
                nationalID: "12345678901234",
                dateOfBirth: "01/01/1970",
                placeOfBirth: "القاهرة",
                educationalQualification: "بكالوريوس",
                militaryServiceStatus: "معفي",
                professionBeforeMonasticism: "معلم",
                dateOfJoiningMonastery: "01/01/1990",
                dateOfWhiteGalabiya: "01/06/1990",
                nameDuringProbation: "راهب",
                dateOfMonasticOrdination: "01/01/1991",
                dateOfPriesthoodOrdination: "01/01/1995",
                dateOfHegumenOrdination: "01/01/2000",
                confessionFather: "ابونا بطرس",
                theologicalStudiesCertificate: "شهادة لاهوتية",
                drivingLicense: "12345678",
                passport: "A12345678",
                dateOfDemise: nil,
                workAndServiceRecords: [
                    WorkServiceRecord(
                        workOrService: "خدمة في الدير",
                        dateFrom: "1991",
                        dateTo: "2000",
                        notes: "خدمة في المكتبة"
                    ),
                    WorkServiceRecord(
                        workOrService: "خدمة بالخارج",
                        dateFrom: "2001",
                        dateTo: "2010",
                        notes: "خدمة في الكنيسة"
                    )
                ]
            )
        )
    }
}

