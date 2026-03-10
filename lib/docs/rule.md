Flutter UI Architecture Rules

From now on, all UI code in this project must follow strict architectural rules to keep the code readable, scalable, and maintainable.

These rules are mandatory.

---

1️⃣ No Logic Inside Views

Views (Pages) must never contain:

* business logic
* validation logic
* API calls
* complex conditions
* state manipulation

Views must only compose UI sections.

All logic must live in:

* Cubit / Bloc
* Controllers
* Dedicated service classes

Views must only describe the UI structure.

---

2️⃣ No Widget Functions

This pattern is forbidden:

Widget _buildSomething() { }

Widget _label(String text) { }

UI must never be built using functions.

Instead, create a dedicated Custom Widget.

Example:

❌ Forbidden:

Widget _label(String text)

✔ Required:

class ExamLabel extends StatelessWidget

---

3️⃣ Every Page Must Be Section-Based

Pages must be composed of clear UI sections.

Example:

CreateExamPage

must look like:

Column(
children: [
CreateExamHeaderSection(),
CreateExamFormSection(),
CreateExamSubmitSection(),
]
)

Each section must live in its own file.

Sections must be reusable widgets.

---

4️⃣ Every Form Field Must Be a Custom Widget

Example:

ExamTitleField
ExamDescriptionField
ExamDurationField
ExamMarksField

Do not place TextFormField directly inside pages.

Each field must be implemented as a reusable widget.

---

5️⃣ Folder Structure for UI

presentation/

pages/
widgets/
sections/
fields/
components/

Example:

widgets/

sections/
exam_title_section.dart
exam_dates_section.dart

fields/
exam_title_field.dart
exam_marks_field.dart

components/
exam_label.dart
exam_divider.dart

---

6️⃣ Pages Must Be Very Small

Opening a page file should immediately reveal the UI structure.

The page should read like a UI blueprint.

Example:

CreateExamPage should visually describe the screen layout without needing to inspect internal widgets.

---

7️⃣ If a Page Exceeds 150 Lines → Refactor

Large pages must be split into smaller UI sections.

A page file should not contain complex UI construction.

---

8️⃣ Shared Code Must Never Be Inside Features

Any shared logic, widgets, models, helpers, or utilities must NEVER be placed inside a feature.

Shared elements must always be placed in:

core/

Examples of shared code:

* shared models
* reusable widgets
* utilities
* constants
* services
* validation helpers

Example:

core/

models/
question_model.dart

widgets/
custom_button.dart
custom_text.dart

utils/
validation.dart
routes.dart

If a class is used by more than one feature, it must be moved to the core layer.

Placing shared code inside features is strictly forbidden.

---

9️⃣ Each Feature Must Contain Only Feature-Specific Code

Features must contain only code that belongs specifically to that feature.

Example:

features/

exam/
ai/
question_bank/

The exam feature must not contain:

* AI logic
* shared widgets
* shared models
* utilities used by other features

If something becomes reusable, it must be moved to core.

---

🔟 Always Use Logical Naming and Organization

Every file must be placed in the most logical location.

Examples:

Form fields → widgets/fields
Page sections → widgets/sections
Reusable UI pieces → widgets/components

The project must remain clean, structured, and predictable.

---

Goal:

When opening any page in the project, a developer should immediately understand the UI layout and navigate the codebase easily.

The architecture must always remain clean, modular, and logically organized.
