import Foundation
import SwiftUI

// MARK: - Appliance Model
struct Appliance: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var category: ApplianceCategory
    var brand: String
    var model: String
    var purchaseDate: Date
    var wattage: Double
    var notes: String
    var lastMaintenanceDate: Date?
    var maintenanceIntervalDays: Int
    
    init(
        id: UUID = UUID(),
        name: String,
        category: ApplianceCategory,
        brand: String = "",
        model: String = "",
        purchaseDate: Date = Date(),
        wattage: Double = 0,
        notes: String = "",
        lastMaintenanceDate: Date? = nil,
        maintenanceIntervalDays: Int = 90
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.brand = brand
        self.model = model
        self.purchaseDate = purchaseDate
        self.wattage = wattage
        self.notes = notes
        self.lastMaintenanceDate = lastMaintenanceDate
        self.maintenanceIntervalDays = maintenanceIntervalDays
    }
    
    var nextMaintenanceDate: Date? {
        guard let lastDate = lastMaintenanceDate else { return nil }
        return Calendar.current.date(byAdding: .day, value: maintenanceIntervalDays, to: lastDate)
    }
    
    var needsMaintenance: Bool {
        guard let nextDate = nextMaintenanceDate else { return false }
        return nextDate <= Date()
    }
    
    var daysUntilMaintenance: Int? {
        guard let nextDate = nextMaintenanceDate else { return nil }
        return Calendar.current.dateComponents([.day], from: Date(), to: nextDate).day
    }
}

// MARK: - Appliance Category
enum ApplianceCategory: String, Codable, CaseIterable, Identifiable {
    case washingMachine = "Washing Machine"
    case dryer = "Dryer"
    case refrigerator = "Refrigerator"
    case freezer = "Freezer"
    case dishwasher = "Dishwasher"
    case oven = "Oven"
    case microwave = "Microwave"
    case stove = "Stove"
    case vacuum = "Vacuum"
    case airConditioner = "Air Conditioner"
    case heater = "Heater"
    case coffeeMaker = "Coffee Maker"
    case toaster = "Toaster"
    case blender = "Blender"
    case kettle = "Electric Kettle"
    case iron = "Iron"
    case airPurifier = "Air Purifier"
    case humidifier = "Humidifier"
    case dehumidifier = "Dehumidifier"
    case fan = "Fan"
    case other = "Other"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .washingMachine: return "washer"
        case .dryer: return "dryer"
        case .refrigerator: return "refrigerator"
        case .freezer: return "snowflake"
        case .dishwasher: return "dishwasher"
        case .oven: return "oven"
        case .microwave: return "microwave"
        case .stove: return "flame"
        case .vacuum: return "fan.floor"
        case .airConditioner: return "air.conditioner.horizontal"
        case .heater: return "heater.vertical"
        case .coffeeMaker: return "cup.and.saucer"
        case .toaster: return "toaster"
        case .blender: return "blender"
        case .kettle: return "mug"
        case .iron: return "tshirt"
        case .airPurifier: return "aqi.medium"
        case .humidifier: return "humidity"
        case .dehumidifier: return "humidity.fill"
        case .fan: return "fan"
        case .other: return "questionmark.circle"
        }
    }
    
    var defaultWattage: Double {
        switch self {
        case .washingMachine: return 500
        case .dryer: return 3000
        case .refrigerator: return 150
        case .freezer: return 100
        case .dishwasher: return 1800
        case .oven: return 2500
        case .microwave: return 1200
        case .stove: return 2000
        case .vacuum: return 1400
        case .airConditioner: return 3500
        case .heater: return 1500
        case .coffeeMaker: return 1000
        case .toaster: return 900
        case .blender: return 500
        case .kettle: return 1500
        case .iron: return 1200
        case .airPurifier: return 50
        case .humidifier: return 40
        case .dehumidifier: return 300
        case .fan: return 60
        case .other: return 100
        }
    }
    
    var maintenanceTips: [String] {
        switch self {
        case .washingMachine:
            return [
                "Clean the drum monthly with a hot wash cycle",
                "Check and clean the filter regularly",
                "Leave the door open after use to prevent mold",
                "Wipe door seals to remove debris"
            ]
        case .dryer:
            return [
                "Clean the lint filter after every use",
                "Check and clean the exhaust duct yearly",
                "Wipe the drum interior monthly",
                "Inspect the door seal for wear"
            ]
        case .refrigerator:
            return [
                "Clean condenser coils twice a year",
                "Check door seals for tight closure",
                "Keep interior temperature at 37°F (3°C)",
                "Defrost freezer if ice builds up"
            ]
        case .freezer:
            return [
                "Defrost when ice exceeds 1/4 inch",
                "Clean interior surfaces quarterly",
                "Check door gaskets for proper seal",
                "Keep at 0°F (-18°C) for best efficiency"
            ]
        case .dishwasher:
            return [
                "Clean the filter weekly",
                "Run empty hot cycle monthly with vinegar",
                "Check spray arms for clogs",
                "Wipe door edges and gaskets regularly"
            ]
        case .oven:
            return [
                "Clean spills immediately when cooled",
                "Use self-clean feature sparingly",
                "Check door seal integrity",
                "Remove and clean racks monthly"
            ]
        case .microwave:
            return [
                "Clean interior weekly with damp cloth",
                "Steam-clean with water and lemon",
                "Check door seal regularly",
                "Never run empty"
            ]
        case .stove:
            return [
                "Clean burners and grates regularly",
                "Check gas connections if applicable",
                "Wipe control knobs and panels",
                "Clean drip pans frequently"
            ]
        case .vacuum:
            return [
                "Empty dust container after each use",
                "Clean or replace filters monthly",
                "Check brushroll for hair and debris",
                "Inspect hoses for clogs"
            ]
        case .airConditioner:
            return [
                "Clean or replace filters monthly",
                "Check refrigerant levels annually",
                "Clean outdoor unit coils",
                "Ensure proper drainage"
            ]
        case .heater:
            return [
                "Dust heating elements regularly",
                "Check for unusual odors",
                "Inspect power cord for damage",
                "Keep area around heater clear"
            ]
        case .coffeeMaker:
            return [
                "Descale monthly with vinegar solution",
                "Clean carafe and filter basket daily",
                "Wipe exterior surfaces",
                "Replace water filter as needed"
            ]
        case .toaster:
            return [
                "Empty crumb tray weekly",
                "Clean exterior with damp cloth",
                "Never use metal utensils inside",
                "Check cord for damage"
            ]
        case .blender:
            return [
                "Clean immediately after use",
                "Disassemble and wash blade carefully",
                "Check gasket for wear",
                "Don't overfill above max line"
            ]
        case .kettle:
            return [
                "Descale monthly with vinegar",
                "Rinse after descaling thoroughly",
                "Wipe exterior regularly",
                "Check cord and base connection"
            ]
        case .iron:
            return [
                "Empty water after each use",
                "Clean soleplate when cool",
                "Descale steam vents monthly",
                "Store upright when cool"
            ]
        case .airPurifier:
            return [
                "Replace filters per manufacturer schedule",
                "Vacuum pre-filters monthly",
                "Wipe exterior and sensors",
                "Check for filter replacement indicators"
            ]
        case .humidifier:
            return [
                "Clean tank and base weekly",
                "Use distilled water when possible",
                "Replace filters as recommended",
                "Dry completely before storage"
            ]
        case .dehumidifier:
            return [
                "Empty water bucket regularly",
                "Clean filter monthly",
                "Check coils for frost buildup",
                "Clean exterior and air vents"
            ]
        case .fan:
            return [
                "Dust blades monthly",
                "Clean grille covers",
                "Lubricate motor bearings yearly",
                "Check cord for damage"
            ]
        case .other:
            return [
                "Read manufacturer's maintenance guide",
                "Keep clean and dust-free",
                "Check power cords regularly",
                "Store properly when not in use"
            ]
        }
    }
}

// MARK: - Maintenance Task
struct MaintenanceTask: Identifiable, Codable {
    let id: UUID
    let applianceId: UUID
    var title: String
    var dueDate: Date
    var isCompleted: Bool
    var completedDate: Date?
    var notes: String
    
    init(
        id: UUID = UUID(),
        applianceId: UUID,
        title: String,
        dueDate: Date,
        isCompleted: Bool = false,
        completedDate: Date? = nil,
        notes: String = ""
    ) {
        self.id = id
        self.applianceId = applianceId
        self.title = title
        self.dueDate = dueDate
        self.isCompleted = isCompleted
        self.completedDate = completedDate
        self.notes = notes
    }
}

// MARK: - Energy Usage
struct EnergyUsage: Identifiable, Codable {
    let id: UUID
    let applianceId: UUID
    let date: Date
    let hoursUsed: Double
    let wattage: Double
    
    var kWh: Double {
        (wattage * hoursUsed) / 1000
    }
    
    init(
        id: UUID = UUID(),
        applianceId: UUID,
        date: Date = Date(),
        hoursUsed: Double,
        wattage: Double
    ) {
        self.id = id
        self.applianceId = applianceId
        self.date = date
        self.hoursUsed = hoursUsed
        self.wattage = wattage
    }
}

// MARK: - Tip Model
struct Tip: Identifiable {
    let id = UUID()
    let category: ApplianceCategory
    let title: String
    let description: String
    let icon: String
    
    static let allTips: [Tip] = [
        // Washing Machine Tips
        Tip(category: .washingMachine, title: "Optimal Load Size", description: "Fill your washing machine to about 75% capacity for best cleaning results. Overloading reduces cleaning efficiency and increases wear.", icon: "scalemass"),
        Tip(category: .washingMachine, title: "Cold Water Savings", description: "Washing in cold water can save up to 90% of energy used per load while still effectively cleaning most clothes.", icon: "thermometer.snowflake"),
        Tip(category: .washingMachine, title: "Regular Drum Cleaning", description: "Run an empty hot water cycle with white vinegar monthly to prevent odor buildup and keep your machine fresh.", icon: "sparkles"),
        
        // Refrigerator Tips
        Tip(category: .refrigerator, title: "Ideal Temperature", description: "Keep your refrigerator between 35-38°F (1.6-3.3°C) for optimal food preservation and energy efficiency.", icon: "thermometer.medium"),
        Tip(category: .refrigerator, title: "Coil Cleaning", description: "Clean condenser coils every 6-12 months to maintain efficiency. Dusty coils make the compressor work harder.", icon: "leaf"),
        Tip(category: .refrigerator, title: "Door Seal Check", description: "Test door seals by closing the door on a piece of paper. If it slides out easily, replace the gasket.", icon: "door.left.hand.closed"),
        
        // Dishwasher Tips
        Tip(category: .dishwasher, title: "Skip Pre-Rinsing", description: "Modern dishwashers don't require pre-rinsing. Just scrape off large food particles to save water and time.", icon: "drop"),
        Tip(category: .dishwasher, title: "Full Loads Only", description: "Run your dishwasher only when full to maximize water and energy efficiency. A full load uses the same resources as a half load.", icon: "tray.full"),
        Tip(category: .dishwasher, title: "Air Dry Setting", description: "Use the air dry setting instead of heated dry to reduce energy consumption by up to 50% per cycle.", icon: "wind"),
        
        // Air Conditioner Tips
        Tip(category: .airConditioner, title: "Filter Maintenance", description: "Clean or replace AC filters every 1-3 months. Dirty filters reduce efficiency and air quality.", icon: "rectangle.stack"),
        Tip(category: .airConditioner, title: "Optimal Temperature", description: "Set your AC to 78°F (26°C) when home. Each degree lower increases energy use by about 3%.", icon: "thermometer.sun"),
        Tip(category: .airConditioner, title: "Seal Air Leaks", description: "Check windows and doors for air leaks. Proper sealing can reduce cooling costs by 10-30%.", icon: "seal"),
        
        // Vacuum Tips
        Tip(category: .vacuum, title: "Empty Regularly", description: "Empty the dust container when it reaches 2/3 full to maintain suction power and efficiency.", icon: "trash"),
        Tip(category: .vacuum, title: "Belt Inspection", description: "Check vacuum belts every 3-6 months. Worn belts reduce brush roll performance.", icon: "circle.dotted"),
        Tip(category: .vacuum, title: "Brush Roll Care", description: "Remove hair and debris wrapped around the brush roll monthly for optimal carpet cleaning.", icon: "scissors"),
        
        // General Energy Tips
        Tip(category: .other, title: "Standby Power", description: "Unplug appliances when not in use. Standby power can account for 5-10% of household electricity use.", icon: "bolt.slash"),
        Tip(category: .other, title: "Energy Star", description: "Look for Energy Star certified appliances. They use 10-50% less energy than standard models.", icon: "star"),
        Tip(category: .other, title: "Peak Hours", description: "Run major appliances during off-peak hours (usually nights and weekends) to potentially save on electricity costs.", icon: "clock"),
        
        // Microwave Tips
        Tip(category: .microwave, title: "Efficient Heating", description: "Use microwave-safe covers to retain moisture and reduce cooking time by up to 25%.", icon: "heat.waves"),
        Tip(category: .microwave, title: "Even Heating", description: "Arrange food in a ring pattern with thicker portions toward the outside for more even cooking.", icon: "circle.dashed"),
        
        // Oven Tips
        Tip(category: .oven, title: "Preheating", description: "Only preheat when necessary. Most dishes don't require a fully preheated oven.", icon: "flame"),
        Tip(category: .oven, title: "Keep Door Closed", description: "Each time you open the oven door, temperature drops 25-50°F, increasing cooking time and energy use.", icon: "door.right.hand.closed"),
        
        // Coffee Maker Tips
        Tip(category: .coffeeMaker, title: "Descaling", description: "Descale your coffee maker monthly with equal parts water and white vinegar to prevent mineral buildup.", icon: "drop.triangle"),
        
        // Iron Tips
        Tip(category: .iron, title: "Distilled Water", description: "Use distilled water to prevent mineral deposits and extend the life of your iron.", icon: "drop.fill"),
        Tip(category: .iron, title: "Proper Storage", description: "Store your iron upright and empty the water reservoir to prevent corrosion.", icon: "arrow.up.square")
    ]
}

// MARK: - Welcome Page
struct WelcomePage: Identifiable {
    let id = UUID()
    let emoji: String
    let title: String
    let description: String
}

let welcomePages: [WelcomePage] = [
    WelcomePage(
        emoji: "🏠",
        title: "Your Home Assistant",
        description: "Keep track of all your household appliances in one convenient place. Never forget when you bought something or when it needs service."
    ),
    WelcomePage(
        emoji: "🔧",
        title: "Smart Maintenance",
        description: "Get timely reminders for appliance maintenance. Extend the life of your devices with regular care and proper upkeep schedules."
    ),
    WelcomePage(
        emoji: "⚡",
        title: "Energy Calculator",
        description: "Calculate and track your energy consumption. Understand how much each appliance costs to run and find ways to save."
    ),
    WelcomePage(
        emoji: "💡",
        title: "Expert Tips",
        description: "Access professional tips and guides for every type of appliance. Learn the best practices to keep your devices running efficiently."
    ),
    WelcomePage(
        emoji: "✨",
        title: "Get Started",
        description: "Start adding your appliances and take control of your home maintenance. Your journey to a well-maintained home begins now!"
    )
]

