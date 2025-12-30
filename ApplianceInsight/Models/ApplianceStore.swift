import Foundation
import SwiftUI

class ApplianceStore: ObservableObject {
    @Published var appliances: [Appliance] = []
    @Published var maintenanceTasks: [MaintenanceTask] = []
    @Published var energyUsages: [EnergyUsage] = []
    @Published var hasCompletedOnboarding: Bool = false
    @Published var electricityRate: Double = 0.12 // Default rate per kWh
    @Published var currency: String = "USD"
    
    private let appliancesKey = "savedAppliances"
    private let tasksKey = "savedMaintenanceTasks"
    private let energyKey = "savedEnergyUsages"
    private let onboardingKey = "hasCompletedOnboarding"
    private let rateKey = "electricityRate"
    private let currencyKey = "currency"
    
    init() {
        loadData()
    }
    
    // MARK: - Persistence
    
    func loadData() {
        if let applianceData = UserDefaults.standard.data(forKey: appliancesKey),
           let decoded = try? JSONDecoder().decode([Appliance].self, from: applianceData) {
            appliances = decoded
        }
        
        if let taskData = UserDefaults.standard.data(forKey: tasksKey),
           let decoded = try? JSONDecoder().decode([MaintenanceTask].self, from: taskData) {
            maintenanceTasks = decoded
        }
        
        if let energyData = UserDefaults.standard.data(forKey: energyKey),
           let decoded = try? JSONDecoder().decode([EnergyUsage].self, from: energyData) {
            energyUsages = decoded
        }
        
        hasCompletedOnboarding = UserDefaults.standard.bool(forKey: onboardingKey)
        
        if UserDefaults.standard.object(forKey: rateKey) != nil {
            electricityRate = UserDefaults.standard.double(forKey: rateKey)
        }
        
        if let savedCurrency = UserDefaults.standard.string(forKey: currencyKey) {
            currency = savedCurrency
        }
    }
    
    func saveData() {
        if let encoded = try? JSONEncoder().encode(appliances) {
            UserDefaults.standard.set(encoded, forKey: appliancesKey)
        }
        
        if let encoded = try? JSONEncoder().encode(maintenanceTasks) {
            UserDefaults.standard.set(encoded, forKey: tasksKey)
        }
        
        if let encoded = try? JSONEncoder().encode(energyUsages) {
            UserDefaults.standard.set(encoded, forKey: energyKey)
        }
    }
    
    func completeOnboarding() {
        hasCompletedOnboarding = true
        UserDefaults.standard.set(true, forKey: onboardingKey)
    }
    
    func saveSettings() {
        UserDefaults.standard.set(electricityRate, forKey: rateKey)
        UserDefaults.standard.set(currency, forKey: currencyKey)
    }
    
    // MARK: - Appliance Operations
    
    func addAppliance(_ appliance: Appliance) {
        appliances.append(appliance)
        saveData()
    }
    
    func updateAppliance(_ appliance: Appliance) {
        if let index = appliances.firstIndex(where: { $0.id == appliance.id }) {
            appliances[index] = appliance
            saveData()
        }
    }
    
    func deleteAppliance(_ appliance: Appliance) {
        appliances.removeAll { $0.id == appliance.id }
        maintenanceTasks.removeAll { $0.applianceId == appliance.id }
        energyUsages.removeAll { $0.applianceId == appliance.id }
        saveData()
    }
    
    func getAppliance(by id: UUID) -> Appliance? {
        appliances.first { $0.id == id }
    }
    
    // MARK: - Maintenance Operations
    
    func addMaintenanceTask(_ task: MaintenanceTask) {
        maintenanceTasks.append(task)
        saveData()
    }
    
    func updateMaintenanceTask(_ task: MaintenanceTask) {
        if let index = maintenanceTasks.firstIndex(where: { $0.id == task.id }) {
            maintenanceTasks[index] = task
            saveData()
        }
    }
    
    func deleteMaintenanceTask(_ task: MaintenanceTask) {
        maintenanceTasks.removeAll { $0.id == task.id }
        saveData()
    }
    
    func completeMaintenanceTask(_ task: MaintenanceTask) {
        var updatedTask = task
        updatedTask.isCompleted = true
        updatedTask.completedDate = Date()
        updateMaintenanceTask(updatedTask)
        
        // Update appliance's last maintenance date
        if var appliance = getAppliance(by: task.applianceId) {
            appliance.lastMaintenanceDate = Date()
            updateAppliance(appliance)
        }
    }
    
    func pendingTasks() -> [MaintenanceTask] {
        maintenanceTasks.filter { !$0.isCompleted }
            .sorted { $0.dueDate < $1.dueDate }
    }
    
    func overdueTasks() -> [MaintenanceTask] {
        maintenanceTasks.filter { !$0.isCompleted && $0.dueDate < Date() }
    }
    
    func upcomingTasks(days: Int = 7) -> [MaintenanceTask] {
        let futureDate = Calendar.current.date(byAdding: .day, value: days, to: Date()) ?? Date()
        return maintenanceTasks.filter { !$0.isCompleted && $0.dueDate <= futureDate && $0.dueDate >= Date() }
            .sorted { $0.dueDate < $1.dueDate }
    }
    
    // MARK: - Energy Operations
    
    func addEnergyUsage(_ usage: EnergyUsage) {
        energyUsages.append(usage)
        saveData()
    }
    
    func deleteEnergyUsage(_ usage: EnergyUsage) {
        energyUsages.removeAll { $0.id == usage.id }
        saveData()
    }
    
    func totalEnergyUsage(for period: DateInterval) -> Double {
        energyUsages
            .filter { period.contains($0.date) }
            .reduce(0) { $0 + $1.kWh }
    }
    
    func totalEnergyCost(for period: DateInterval) -> Double {
        totalEnergyUsage(for: period) * electricityRate
    }
    
    func energyUsage(for appliance: Appliance) -> [EnergyUsage] {
        energyUsages.filter { $0.applianceId == appliance.id }
    }
    
    // MARK: - Statistics
    
    func appliancesByCategory() -> [ApplianceCategory: Int] {
        var result: [ApplianceCategory: Int] = [:]
        for appliance in appliances {
            result[appliance.category, default: 0] += 1
        }
        return result
    }
    
    func totalAppliances() -> Int {
        appliances.count
    }
    
    func appliancesNeedingMaintenance() -> [Appliance] {
        appliances.filter { appliance in
            maintenanceTasks.contains { $0.applianceId == appliance.id && !$0.isCompleted && $0.dueDate <= Date() }
        }
    }
}

