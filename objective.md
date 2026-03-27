Build a functional, visually polished Task Management Flutter app. This assignment tests your ability to architect a solution, manage state, implement clean UI/UX, and write maintainable code.


Core Requirements (Must-Have)
Your application must include the following features to be considered complete. Please implement exactly what is listed below:
Task Data Model: Every task must have exactly four fields:
Title (Text string)
Description (Text string)
Due Date (Date format)
Status (Dropdown/Enum: "To-Do", "In Progress", "Done")
Blocked By (Optional: A dropdown to select one other existing task that must be completed before this one).
Screens/UI:
Main List View: Displays all created tasks. Rule: If Task B is "Blocked By" Task A, Task B's UI card should look visually distinct (e.g., greyed out) until Task A is marked "Done".
Task Creation/Edit: A screen or modal to input and save the four required fields.
Required Functionality:
CRUD: Users must be able to Create, Read, Update, and Delete tasks.
Drafts: If a user is typing a new task in the creation screen and accidentally minimizes the app or swipes back, their typed text should remain there when they open the creation screen again.
Search & Filter: 
A text input field on the main screen to search tasks by Title.
A toggle or dropdown on the main screen to filter the list by Status.
Technical Tracks
Choose the track that best highlights your strengths as a builder. In both tracks, simulate a 2-second delay on all Task Creations and Updates. During this 2-second delay, the UI must not freeze, the user must see a clear loading state, and they must be prevented from tapping the "Save" button twice.
Track: The Full-Stack Builder 
Frontend: Flutter & Dart.
Backend: Python (FastAPI, Flask, or Django).
Database: SQLite or PostgreSQL.
Requirement: Connect the Flutter app to your Python REST API.


Stretch Goals (optional) 
If you finish early and want to stand out, implement one of the following features. This is where you show us your high-agency problem-solving skills:
Debounced Autocomplete Search: Upgrade the standard search bar. As the user types, the list should filter instantly, but the underlying logic or API call must be "debounced" (e.g., waiting 300 ms after the user stops typing). Additionally, highlight the matching text within the task titles in the UI results.
Recurring Tasks Logic: Add a "Recurring" toggle (e.g., Daily or Weekly) to the task creation screen. When a recurring task is marked as "Done", the app should automatically generate a duplicate of that task with the Due Date pushed forward to the next cycle, while keeping the original task logged as completed.
Persistent Drag-and-Drop: Allow users to drag and drop tasks on the main list to reorder their priority, ensuring this custom order is saved to the database and persists on app restart.
AI Usage Guidelines
We strongly encourage using AI tools (Claude, ChatGPT, Gemini, Cursor, Copilot) to accelerate your development. In your README, you can include:
The prompts that gave you the most helpful code.
If it happens, an example of a time the AI gave you bad code or hallucinated, and how you fixed it.


Commit History: Commits must be logical, atomic, and cleanly described.

Documentation: Include a README.md with:
Step-by-step setup instructions to run your code.
Which Track (A or B) and which Stretch Goal (if any) you chose.
Your AI Usage report.
