//
//  FathersListView.swift
//  AvaAntony
//
//  Created by Kerolos Magdy on 01/11/2025.
//

import SwiftUI

@available(iOS 17.0, *)
struct FathersListView: View {
    @State private var showAddView = false
    @State private var searchText = ""
    @State private var showFilterSheet = false
    @State private var selectedFilters: Set<FilterOption> = []
    
    // Filter options
    enum FilterOption: String, CaseIterable, Hashable {
        case hasTitle = "الذين لهم لقب"
        case noTitle = "بدون لقب"
        case hasWorkRecords = "لديهم سجلات عمل"
        case deceased = "المتنيحين"
        case alive = "الأحياء"
    }
    
    // Demo data - Static sample data for demonstration
    @State private var fathers: [Father] = [
        // Father 1: Complete data with all fields
        Father(
            name: "ابونا انطونيوس",
            title: "الراهب القمص",
            nameAtBirth: "ميشيل جورج حنا",
            nationalID: "28705123456789",
            dateOfBirth: "15/03/1965",
            placeOfBirth: "القاهرة، مصر",
            educationalQualification: "بكالوريوس في العلوم اللاهوتية",
            militaryServiceStatus: "معفي",
            professionBeforeMonasticism: "معلم في مدرسة الأحد",
            dateOfJoiningMonastery: "10/06/1988",
            dateOfWhiteGalabiya: "25/09/1988",
            nameDuringProbation: "راهب انطونيوس",
            dateOfMonasticOrdination: "05/05/1990",
            dateOfPriesthoodOrdination: "15/08/1995",
            dateOfHegumenOrdination: "20/12/2005",
            confessionFather: "ابونا بولا",
            theologicalStudiesCertificate: "شهادة الدراسات اللاهوتية من معهد الدراسات القبطية - 1993",
            drivingLicense: "87654321",
            passport: "A12345678",
            dateOfDemise: nil,
            workAndServiceRecords: [
                WorkServiceRecord(
                    workOrService: "خدمة في مكتبة الدير",
                    dateFrom: "1990",
                    dateTo: "1995",
                    notes: "إدارة وتنظيم الكتب والمراجع الدينية"
                ),
                WorkServiceRecord(
                    workOrService: "خدمة في كنيسة القديسة مريم",
                    dateFrom: "1995",
                    dateTo: "2005",
                    notes: "خدمة رعوية وروحية للشباب"
                ),
                WorkServiceRecord(
                    workOrService: "خدمة بالخارج - كنيسة لندن",
                    dateFrom: "2006",
                    dateTo: "2012",
                    notes: "خدمة في الكنيسة القبطية الأرثوذكسية بلندن"
                ),
                WorkServiceRecord(
                    workOrService: "رئيس الدير",
                    dateFrom: "2013",
                    dateTo: nil,
                    notes: "إدارة شؤون الدير والرهبان"
                )
            ]
        ),
        
        // Father 2: Most fields populated
        Father(
            name: "ابونا بولس",
            title: "الراهب القمص",
            nameAtBirth: "سمير فؤاد عيد",
            nationalID: "29003123456790",
            dateOfBirth: "22/07/1970",
            placeOfBirth: "الإسكندرية، مصر",
            educationalQualification: "ليسانس الآداب - قسم التاريخ",
            militaryServiceStatus: "أدي الخدمة العسكرية",
            professionBeforeMonasticism: "مهندس مدني",
            dateOfJoiningMonastery: "01/09/1995",
            dateOfWhiteGalabiya: "15/12/1995",
            nameDuringProbation: "راهب بولس",
            dateOfMonasticOrdination: "10/06/1997",
            dateOfPriesthoodOrdination: "20/03/2002",
            dateOfHegumenOrdination: "15/10/2010",
            confessionFather: "ابونا انطونيوس",
            theologicalStudiesCertificate: "شهادة الدراسات اللاهوتية - 2000",
            drivingLicense: "98765432",
            passport: "B23456789",
            dateOfDemise: nil,
            workAndServiceRecords: [
                WorkServiceRecord(
                    workOrService: "خدمة في إدارة الدير",
                    dateFrom: "1997",
                    dateTo: "2005",
                    notes: "إدارة الشؤون المالية والإدارية"
                ),
                WorkServiceRecord(
                    workOrService: "خدمة في كنيسة مار مرقس",
                    dateFrom: "2002",
                    dateTo: "2010",
                    notes: "خدمة رعوية ومتابعة الأسر"
                ),
                WorkServiceRecord(
                    workOrService: "خدمة بالخارج - أستراليا",
                    dateFrom: "2011",
                    dateTo: "2018",
                    notes: "خدمة في الكنيسة القبطية بمدينة سيدني"
                )
            ]
        ),
        
        // Father 3: Moderate data
        Father(
            name: "ابونا بطرس",
            title: nil,
            nameAtBirth: "جورج صبحي فريد",
            nationalID: "29312123456791",
            dateOfBirth: "08/11/1975",
            placeOfBirth: "أسيوط، مصر",
            educationalQualification: "بكالوريوس في التربية",
            militaryServiceStatus: "معفي",
            professionBeforeMonasticism: "مدرس",
            dateOfJoiningMonastery: "15/03/2000",
            dateOfWhiteGalabiya: "01/07/2000",
            nameDuringProbation: "راهب بطرس",
            dateOfMonasticOrdination: "20/09/2002",
            dateOfPriesthoodOrdination: "10/05/2008",
            dateOfHegumenOrdination: nil,
            confessionFather: "ابونا بولس",
            theologicalStudiesCertificate: "شهادة الدراسات اللاهوتية - 2005",
            drivingLicense: nil,
            passport: "C34567890",
            dateOfDemise: nil,
            workAndServiceRecords: [
                WorkServiceRecord(
                    workOrService: "خدمة في التعليم الديني",
                    dateFrom: "2002",
                    dateTo: "2010",
                    notes: "تدريس العلوم الدينية واللاهوتية"
                ),
                WorkServiceRecord(
                    workOrService: "خدمة في الكنيسة",
                    dateFrom: "2008",
                    dateTo: nil,
                    notes: "خدمة رعوية وإرشاد روحي"
                )
            ]
        ),
        
        // Father 4: Minimal data to show partial info
        Father(
            name: "ابونا مرقس",
            title: nil,
            nameAtBirth: "مينا كمال سعد",
            nationalID: "29703123456792",
            dateOfBirth: "30/04/1980",
            placeOfBirth: "المنيا، مصر",
            educationalQualification: "بكالوريوس في التجارة",
            militaryServiceStatus: nil,
            professionBeforeMonasticism: "محاسب",
            dateOfJoiningMonastery: "05/08/2010",
            dateOfWhiteGalabiya: "20/11/2010",
            nameDuringProbation: "راهب مرقس",
            dateOfMonasticOrdination: "15/06/2012",
            dateOfPriesthoodOrdination: nil,
            dateOfHegumenOrdination: nil,
            confessionFather: "ابونا بطرس",
            theologicalStudiesCertificate: nil,
            drivingLicense: "11223344",
            passport: nil,
            dateOfDemise: nil,
            workAndServiceRecords: [
                WorkServiceRecord(
                    workOrService: "خدمة في المحاسبة",
                    dateFrom: "2012",
                    dateTo: nil,
                    notes: "إدارة الحسابات المالية للدير"
                )
            ]
        ),
        
        // Father 5: Very minimal data
        Father(
            name: "ابونا لوقا",
            title: nil,
            nameAtBirth: nil,
            nationalID: nil,
            dateOfBirth: "12/09/1985",
            placeOfBirth: "القاهرة",
            educationalQualification: nil,
            militaryServiceStatus: nil,
            professionBeforeMonasticism: nil,
            dateOfJoiningMonastery: "01/01/2015",
            dateOfWhiteGalabiya: "15/04/2015",
            nameDuringProbation: nil,
            dateOfMonasticOrdination: "10/08/2017",
            dateOfPriesthoodOrdination: nil,
            dateOfHegumenOrdination: nil,
            confessionFather: nil,
            theologicalStudiesCertificate: nil,
            drivingLicense: nil,
            passport: nil,
            dateOfDemise: nil,
            workAndServiceRecords: nil
        ),
        
        // Father 6: Deceased father example
        Father(
            name: "ابونا يوحنا",
            title: "الراهب القمص",
            nameAtBirth: "حبيب إبراهيم شحات",
            nationalID: "28105123456793",
            dateOfBirth: "03/01/1930",
            placeOfBirth: "الفيوم، مصر",
            educationalQualification: "ليسانس الآداب",
            militaryServiceStatus: "معفي",
            professionBeforeMonasticism: "كاتب",
            dateOfJoiningMonastery: "20/05/1955",
            dateOfWhiteGalabiya: "10/09/1955",
            nameDuringProbation: "راهب يوحنا",
            dateOfMonasticOrdination: "15/03/1958",
            dateOfPriesthoodOrdination: "05/06/1965",
            dateOfHegumenOrdination: "12/12/1980",
            confessionFather: "ابونا أنبا شنودة",
            theologicalStudiesCertificate: "شهادة الدراسات اللاهوتية - 1960",
            drivingLicense: nil,
            passport: nil,
            dateOfDemise: "25/12/2020",
            workAndServiceRecords: [
                WorkServiceRecord(
                    workOrService: "خدمة في الدير",
                    dateFrom: "1958",
                    dateTo: "1980",
                    notes: "خدمة شاملة في جميع أعمال الدير"
                ),
                WorkServiceRecord(
                    workOrService: "رئيس الدير",
                    dateFrom: "1980",
                    dateTo: "2000",
                    notes: "إدارة ورعاية الدير والرهبان"
                ),
                WorkServiceRecord(
                    workOrService: "خدمة روحية متفرغة",
                    dateFrom: "2000",
                    dateTo: "2020",
                    notes: "إرشاد روحي وكتابة مؤلفات دينية"
                )
            ]
        )
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [
                        Color(.systemBackground),
                        Color(.systemBackground).opacity(0.8)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Search and Filter Bar
                    searchAndFilterBar
                    
                    // List or Empty State
                    if filteredFathers.isEmpty {
                        emptyStateView
                    } else {
                        listView
                    }
                }
            }
            .navigationTitle("الاباء")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 16) {
                        // Filter Button
                        Button {
                            showFilterSheet = true
                        } label: {
                            ZStack(alignment: .topTrailing) {
                                Image(systemName: selectedFilters.isEmpty ? "line.3.horizontal.decrease.circle" : "line.3.horizontal.decrease.circle.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(selectedFilters.isEmpty ? .blue : .orange)
                                
                                if !selectedFilters.isEmpty {
                                    Text("\(selectedFilters.count)")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundColor(.white)
                                        .padding(4)
                                        .background(Circle().fill(Color.red))
                                        .offset(x: 8, y: -8)
                                }
                            }
                        }
                        
                        // Add Button
                        Button {
                            showAddView = true
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 28))
                                .foregroundColor(.blue)
                        }
                    }
                }
            }
            .sheet(isPresented: $showFilterSheet) {
                filterSheet
            }
            .sheet(isPresented: $showAddView) {
                AddFatherView { newFather in
                    fathers.append(newFather)
                }
            }
        }
    }
    
    // MARK: - Filtered Fathers
    private var filteredFathers: [Father] {
        var filtered = fathers
        
        // Apply search filter
        if !searchText.isEmpty {
            filtered = filtered.filter { father in
                father.name.localizedCaseInsensitiveContains(searchText) ||
                father.nameAtBirth?.localizedCaseInsensitiveContains(searchText) ?? false ||
                father.title?.localizedCaseInsensitiveContains(searchText) ?? false ||
                father.placeOfBirth?.localizedCaseInsensitiveContains(searchText) ?? false ||
                father.confessionFather?.localizedCaseInsensitiveContains(searchText) ?? false
            }
        }
        
        // Apply selected filters (AND logic - all filters must match)
        if !selectedFilters.isEmpty {
            filtered = filtered.filter { father in
                var matchesAll = true
                
                for filter in selectedFilters {
                    let matches: Bool
                    switch filter {
                    case .hasTitle:
                        matches = father.title != nil && !father.title!.isEmpty
                    case .noTitle:
                        matches = father.title == nil || father.title!.isEmpty
                    case .hasWorkRecords:
                        matches = father.workAndServiceRecords != nil && !father.workAndServiceRecords!.isEmpty
                    case .deceased:
                        matches = father.dateOfDemise != nil && !father.dateOfDemise!.isEmpty
                    case .alive:
                        matches = father.dateOfDemise == nil || father.dateOfDemise!.isEmpty
                    }
                    
                    if !matches {
                        matchesAll = false
                        break
                    }
                }
                
                return matchesAll
            }
        }
        
        return filtered
    }
    
    // MARK: - Search and Filter Bar
    private var searchAndFilterBar: some View {
        VStack(spacing: 12) {
            // Search Bar
            HStack(spacing: 12) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                
                TextField("ابحث عن أب...", text: $searchText)
                    .textFieldStyle(.plain)
                
                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemGray6))
            )
            
            // Active Filter Badges (if any filters are active)
            if !selectedFilters.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(selectedFilters.sorted(by: { $0.rawValue < $1.rawValue })), id: \.self) { filter in
                            HStack(spacing: 6) {
                                Text(filter.rawValue)
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(.orange)
                                
                                Button {
                                    selectedFilters.remove(filter)
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(.orange)
                                        .font(.system(size: 14))
                                }
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.orange.opacity(0.1))
                            )
                        }
                        
                        // Clear All Button
                        Button {
                            selectedFilters.removeAll()
                        } label: {
                            HStack(spacing: 4) {
                                Text("مسح الكل")
                                    .font(.system(size: 13, weight: .medium))
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 14))
                            }
                            .foregroundColor(.red)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.red.opacity(0.1))
                            )
                        }
                    }
                    .padding(.horizontal, 4)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(.systemBackground))
    }
    
    // MARK: - Filter Sheet
    private var filterSheet: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(FilterOption.allCases, id: \.self) { option in
                        Button {
                            if selectedFilters.contains(option) {
                                selectedFilters.remove(option)
                            } else {
                                // Handle mutually exclusive filters
                                if option == .hasTitle {
                                    selectedFilters.remove(.noTitle)
                                } else if option == .noTitle {
                                    selectedFilters.remove(.hasTitle)
                                } else if option == .deceased {
                                    selectedFilters.remove(.alive)
                                } else if option == .alive {
                                    selectedFilters.remove(.deceased)
                                }
                                selectedFilters.insert(option)
                            }
                        } label: {
                            HStack {
                                Text(option.rawValue)
                                    .foregroundColor(.primary)
                                
                                Spacer()
                                
                                if selectedFilters.contains(option) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.blue)
                                        .font(.system(size: 20))
                                } else {
                                    Image(systemName: "circle")
                                        .foregroundColor(.secondary)
                                        .font(.system(size: 20))
                                }
                            }
                        }
                    }
                } header: {
                    Text("خيارات التصفية")
                        .font(.system(size: 16, weight: .semibold))
                } footer: {
                    if !selectedFilters.isEmpty {
                        Text("يمكنك اختيار عدة تصفيات في نفس الوقت")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                }
                
                if !selectedFilters.isEmpty {
                    Section {
                        Button {
                            selectedFilters.removeAll()
                        } label: {
                            HStack {
                                Spacer()
                                Text("مسح جميع التصفيات")
                                    .foregroundColor(.red)
                                    .fontWeight(.semibold)
                                Spacer()
                            }
                        }
                    }
                }
            }
            .navigationTitle("التصفية")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("إغلاق") {
                        showFilterSheet = false
                    }
                }
            }
        }
    }
    
    // MARK: - List View
    private var listView: some View {
        List {
            ForEach(filteredFathers) { father in
                NavigationLink {
                    FatherDetailView(father: father) { updatedFather in
                        updateFather(updatedFather, originalId: father.id)
                    }
                } label: {
                    FatherRowView(father: father)
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }
    
    // MARK: - Update Father
    private func updateFather(_ updatedFather: Father, originalId: UUID) {
        if let index = fathers.firstIndex(where: { $0.id == originalId }) {
            fathers[index] = updatedFather
        }
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            if !searchText.isEmpty || !selectedFilters.isEmpty {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 60))
                    .foregroundColor(.secondary)
                
                Text("لا توجد نتائج")
                    .font(.title2)
                    .foregroundColor(.secondary)
                
                Text("جرب البحث بكلمات مختلفة أو غير التصفية")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                
                Button {
                    searchText = ""
                    selectedFilters.removeAll()
                } label: {
                    Text("مسح البحث والتصفية")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.blue)
                        )
                }
                .padding(.top, 8)
            } else {
                Image(systemName: "person.3.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.secondary)
                
                Text("لا توجد بيانات")
                    .font(.title2)
                    .foregroundColor(.secondary)
            }
        }
    }
}

// MARK: - Father Row View
struct FatherRowView: View {
    let father: Father
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.blue.opacity(0.2), Color.purple.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 50, height: 50)
                
                Image(systemName: "person.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.blue)
            }
            
            // Name
            VStack(alignment: .leading, spacing: 4) {
                Text("الاسم")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(father.name)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.primary)
            }
            
            Spacer()
            
            // Chevron
            Image(systemName: "chevron.left")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
        )
    }
}

// MARK: - Preview
@available(iOS 17.0, *)
#Preview {
    FathersListView()
}

