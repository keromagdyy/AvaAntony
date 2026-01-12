//
//  Father.swift
//  AvaAntony
//
//  Created by Kerolos Magdy on 01/11/2025.
//

import Foundation

struct Father: Identifiable, Hashable {
    let id: UUID
    let name: String
    let profileImageData: Data? // Profile image as data
    
    // Personal Information
    let title: String? // الراهب القمص
    let nameAtBirth: String? // الاسم بالميلاد
    let nationalID: String? // رقم قومي
    let dateOfBirth: String? // تاريخ الميلاد
    let placeOfBirth: String? // محل الميلاد
    let educationalQualification: String? // المؤهل الدراسي
    let militaryServiceStatus: String? // موقف التجنيد
    let professionBeforeMonasticism: String? // الوظيفة قبل الرهبنة
    
    // Monastic Life
    let dateOfJoiningMonastery: String? // تاريخ الالتحاق بالدير
    let dateOfWhiteGalabiya: String? // تاريخ ارتداء الجلباب الابيض
    let nameDuringProbation: String? // الاسم في فترة الاختبار
    let dateOfMonasticOrdination: String? // تاريخ الرهبنة
    let dateOfPriesthoodOrdination: String? // تاريخ القسيسية
    let dateOfHegumenOrdination: String? // تاريخ القمصية
    let confessionFather: String? // أب الاعتراف
    
    // Documents
    let theologicalStudiesCertificate: String? // شهادة دراسات لاهوتية
    let drivingLicense: String? // رخصة قيادة
    let passport: String? // جواز سفر
    
    // Other
    let dateOfDemise: String? // تاريخ النياحة
    
    // Work and Service Records
    let workAndServiceRecords: [WorkServiceRecord]? // ملاحظات شخصية وأعماله بالدير والخدمة بالخارج

    // Dynamic custom categories and fields
    let customCategories: [FatherCategory]? // أقسام وحقول مخصصة يضيفها المستخدم
    
    init(
        id: UUID = UUID(),
        name: String,
        profileImageData: Data? = nil,
        title: String? = nil,
        nameAtBirth: String? = nil,
        nationalID: String? = nil,
        dateOfBirth: String? = nil,
        placeOfBirth: String? = nil,
        educationalQualification: String? = nil,
        militaryServiceStatus: String? = nil,
        professionBeforeMonasticism: String? = nil,
        dateOfJoiningMonastery: String? = nil,
        dateOfWhiteGalabiya: String? = nil,
        nameDuringProbation: String? = nil,
        dateOfMonasticOrdination: String? = nil,
        dateOfPriesthoodOrdination: String? = nil,
        dateOfHegumenOrdination: String? = nil,
        confessionFather: String? = nil,
        theologicalStudiesCertificate: String? = nil,
        drivingLicense: String? = nil,
        passport: String? = nil,
        dateOfDemise: String? = nil,
        workAndServiceRecords: [WorkServiceRecord]? = nil,
        customCategories: [FatherCategory]? = nil
    ) {
        self.id = id
        self.name = name
        self.profileImageData = profileImageData
        self.title = title
        self.nameAtBirth = nameAtBirth
        self.nationalID = nationalID
        self.dateOfBirth = dateOfBirth
        self.placeOfBirth = placeOfBirth
        self.educationalQualification = educationalQualification
        self.militaryServiceStatus = militaryServiceStatus
        self.professionBeforeMonasticism = professionBeforeMonasticism
        self.dateOfJoiningMonastery = dateOfJoiningMonastery
        self.dateOfWhiteGalabiya = dateOfWhiteGalabiya
        self.nameDuringProbation = nameDuringProbation
        self.dateOfMonasticOrdination = dateOfMonasticOrdination
        self.dateOfPriesthoodOrdination = dateOfPriesthoodOrdination
        self.dateOfHegumenOrdination = dateOfHegumenOrdination
        self.confessionFather = confessionFather
        self.theologicalStudiesCertificate = theologicalStudiesCertificate
        self.drivingLicense = drivingLicense
        self.passport = passport
        self.dateOfDemise = dateOfDemise
        self.workAndServiceRecords = workAndServiceRecords
        self.customCategories = customCategories
    }
}

struct WorkServiceRecord: Identifiable, Hashable {
    let id = UUID()
    let workOrService: String // العمل أو الخدمة
    let dateFrom: String? // من
    let dateTo: String? // إلى
    let notes: String? // ملاحظات
}

// MARK: - Dynamic Categories/Fields
struct FatherCategory: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let fields: [FatherField]
}

struct FatherField: Identifiable, Hashable {
    let id: UUID
    let key: String
    let value: String // For text fields
    let imageData: Data? // For image fields (documents)
    
    init(key: String, value: String = "", imageData: Data? = nil) {
        self.id = UUID()
        self.key = key
        self.value = value
        self.imageData = imageData
    }
}

