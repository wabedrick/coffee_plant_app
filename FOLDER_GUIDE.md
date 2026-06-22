#  Folder Structure Guide

## Quick Reference: What Goes Where?

###  When Creating New Files, Use This Guide:

---

##  **lib/core/** - Core Application Components

### **core/config/**
Place app-wide configuration files:
- \irebase_options.dart\ - Firebase configuration 
- \pp_router.dart\ - Navigation routes 
- \pp_config.dart\ - Environment configs
- \pi_config.dart\ - API endpoints

### **core/constants/**
Immutable values used throughout app:
- \pp_constants.dart\ - General app constants
- \sset_constants.dart\ - Asset paths
- \pi_constants.dart\ - API endpoints/keys
- \string_constants.dart\ - String literals

### **core/theme/**
UI styling and theming:
- \pp_theme.dart\ - Main theme configuration
- \pp_colors.dart\ - Color palette
- \pp_text_styles.dart\ - Text styles
- \pp_dimensions.dart\ - Spacing, sizes

### **core/utils/**
Helper functions and utilities:
- \logger.dart\ - Logging utility
- \image_helper.dart\ - Image processing
- \alidators.dart\ - Form validation
- \date_formatter.dart\ - Date formatting

---

##  **lib/features/** - Feature Modules

### Each feature follows this structure:

\\\
features/disease_detection/
 data/
    models/              # Data transfer objects (DTOs)
    repositories/        # Repository implementations
 domain/
    entities/            # Business objects
    repositories/        # Repository interfaces
    usecases/           # Business logic
 presentation/
     screens/            # Full page screens
     widgets/            # Screen-specific widgets
     providers/          # State management
\\\

### **When to create a new feature?**
- Different business domain (auth, profile, chat, feed)
- Can work independently
- Has its own models/logic

### **data/models/**
- JSON serializable classes
- API response models
- Database models
Example: \disease_model.dart\, \detection_history_model.dart\

### **data/repositories/**
- Implement domain repository interfaces
- Handle data sources (API, Firebase, local DB)
Example: \disease_repository_impl.dart\

### **domain/entities/**
- Pure Dart classes
- Business objects
- No external dependencies
Example: \disease_entity.dart\, \prediction_entity.dart\

### **domain/repositories/**
- Abstract classes (interfaces)
- Define contracts
Example: \disease_repository.dart\

### **domain/usecases/**
- Single responsibility business logic
- One class = one action
Example: \detect_disease_usecase.dart\, \save_detection_usecase.dart\

### **presentation/screens/**
- Complete pages
- Use providers for state
Example: \home_screen.dart\, \camera_screen.dart\

### **presentation/widgets/**
- Feature-specific reusable components
- Used within feature screens
Example: \disease_card.dart\, \confidence_bar.dart\

### **presentation/providers/**
- Riverpod providers
- State management for screens
Example: \disease_detection_provider.dart\

---

##  **lib/shared/** - Shared Across Features

### **shared/services/**
Services used by multiple features:
- \irebase_service.dart\ - Firebase operations
- \ml_service.dart\ - Machine learning inference
- \camera_service.dart\ - Camera operations
- \storage_service.dart\ - Local storage
- \nalytics_service.dart\ - Analytics

### **shared/widgets/**
Reusable UI components used everywhere:
- \custom_button.dart\ - Styled buttons
- \loading_indicator.dart\ - Loading states
- \rror_widget.dart\ - Error displays
- \custom_app_bar.dart\ - App bar variants
- \image_placeholder.dart\ - Image placeholders

---

##  **assets/** - Static Resources

### **assets/models/**
- \resnet34_optimized.ptl\ - PyTorch Lite model
- \*.ptl\ - Other PyTorch Lite models

### **assets/images/**
- \logo.png\
- \placeholder.png\
- \onboarding/*.png\

### **assets/icons/**
- \disease_*.svg\
- Custom icon files

### **assets/fonts/** (create if needed)
- \Poppins-Regular.ttf\
- \Poppins-Bold.ttf\

### **assets/**
- \labels.txt\ - ML model labels

---

##  **test/** - Testing

Mirror the lib/ structure:
\\\
test/
 features/
    disease_detection/
        data/
        domain/
        presentation/
 shared/
 core/
\\\

---

##  Decision Flow Chart

**Creating a new file? Ask:**

1. **Is it configuration?**
    \lib/core/config/\

2. **Is it a constant value?**
    \lib/core/constants/\

3. **Is it styling/theme?**
    \lib/core/theme/\

4. **Is it a utility function?**
    \lib/core/utils/\

5. **Is it feature-specific business logic?**
    \lib/features/<feature>/domain/\

6. **Is it a data model from API/DB?**
    \lib/features/<feature>/data/models/\

7. **Is it a UI screen?**
    \lib/features/<feature>/presentation/screens/\

8. **Is it a service used by multiple features?**
    \lib/shared/services/\

9. **Is it a reusable widget?**
   - Used only in one feature?  \lib/features/<feature>/presentation/widgets/\
   - Used everywhere?  \lib/shared/widgets/\

---

##  Best Practices

1. **One file = One class** (unless closely related)
2. **Use barrel files** (\index.dart\) for clean imports
3. **Name files after their class** (snake_case)
4. **Group related files** in subdirectories
5. **Keep features independent**
6. **Share only when necessary**

---

##  Common Mistakes

 Putting business logic in screens
 Use usecases in domain layer

 Mixing data models with entities
 Separate concerns: models in data/, entities in domain/

 Creating god services
 Single responsibility per service

 Putting everything in shared/
 Keep feature-specific code in features/

---

##  Examples

### Adding a new disease detection feature:

1. Entity: \lib/features/disease_detection/domain/entities/disease_entity.dart\
2. Repository interface: \lib/features/disease_detection/domain/repositories/disease_repository.dart\
3. Use case: \lib/features/disease_detection/domain/usecases/detect_disease_usecase.dart\
4. Model: \lib/features/disease_detection/data/models/disease_model.dart\
5. Repository impl: \lib/features/disease_detection/data/repositories/disease_repository_impl.dart\
6. Provider: \lib/features/disease_detection/presentation/providers/detection_provider.dart\
7. Screen: \lib/features/disease_detection/presentation/screens/detection_screen.dart\
8. Widget: \lib/features/disease_detection/presentation/widgets/result_card.dart\

---

**Remember**: Clean Architecture = Separation of Concerns + Dependency Rule!

