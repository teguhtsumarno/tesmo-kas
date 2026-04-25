# Export Button Location Guide

## Visual Layout

### Header List Screen (Main Screen)

```
┌─────────────────────────────────────────────────────┐
│  Tesmo Kas                              ⚙️ Settings │
├─────────────────────────────────────────────────────┤
│                                                     │
│  ┌─────────────────────────────────────────────┐   │
│  │ 💼 Kas Umum                    Rp 5.000.000 │   │
│  │    Kas Operasional Bulanan                  │   │
│  │    25 Apr 2026                              │   │
│  │                                             │   │
│  │                          📥 ✏️ 🗑️           │   │
│  │                          ↑  ↑  ↑            │   │
│  │                       Export Edit Delete    │   │
│  └─────────────────────────────────────────────┘   │
│                                                     │
│  ┌─────────────────────────────────────────────┐   │
│  │ 💼 Kas Khusus                  Rp 2.500.000 │   │
│  │    Kas Proyek A                             │   │
│  │    20 Apr 2026                              │   │
│  │                                             │   │
│  │                          📥 ✏️ 🗑️           │   │
│  └─────────────────────────────────────────────┘   │
│                                                     │
│                    ➕ Buku Kas Baru                │
└─────────────────────────────────────────────────────┘
```

## Button Details

### Export Button (📥)
- **Icon**: Download icon (`Icons.download_outlined`)
- **Color**: Green (#4CAF50)
- **Position**: Bottom right of each card, first icon
- **Action**: Exports book to Excel file
- **Feedback**: Shows loading message, then success/error message

### Edit Button (✏️)
- **Icon**: Edit icon (`Icons.edit_outlined`)
- **Color**: Blue
- **Position**: Bottom right of each card, second icon
- **Action**: Opens edit screen for the book

### Delete Button (🗑️)
- **Icon**: Delete icon (`Icons.delete_outline`)
- **Color**: Red
- **Position**: Bottom right of each card, third icon
- **Action**: Deletes the book and all its transactions

## How to Find the Export Button

### Step 1: Open the App
Launch Tesmo Kas and you'll see the main screen with your financial books listed.

### Step 2: Look at Each Card
Each book is displayed as a card with:
- Book icon (💼)
- Book name
- Description (if available)
- Creation date
- Current balance
- **Three action buttons at the bottom right**

### Step 3: Identify the Export Button
The **first button on the right** (green download icon) is the export button.

```
Card Layout:
┌──────────────────────────────────────┐
│ 💼 Book Name                Balance  │
│    Description                       │
│    Date                              │
│                                      │
│                    📥 ✏️ 🗑️         │
│                    ↑                 │
│                 EXPORT               │
└──────────────────────────────────────┘
```

## Tapping the Export Button

### What Happens
1. **Tap** the green download icon (📥)
2. **See** loading message: "Membuat file Excel..."
3. **Wait** for processing (1-2 seconds)
4. **See** success message: "File berhasil disimpan: [Book Name].xlsx"

### File Location
After export, the file is saved to:
- **Android**: Documents folder (accessible via Files app)
- **iOS**: App Documents folder (accessible via Files app)

## Button Spacing

The three buttons are arranged horizontally with small spacing:

```
📥  ✏️  🗑️
↑   ↑   ↑
4px 4px 4px spacing between buttons
```

## Accessibility

- **Touch Target Size**: 40x40 pixels (meets accessibility standards)
- **Color Contrast**: Green on white background (high contrast)
- **Icon Clarity**: Clear, recognizable icons
- **Feedback**: Immediate visual feedback with messages

## Troubleshooting

### Can't See the Export Button?
- Make sure you're on the main header list screen
- Scroll down if the card is partially visible
- Check that the app is fully loaded

### Button Not Responding?
- Tap directly on the green icon
- Make sure you're not tapping the card itself (which opens the book)
- Try again if the app is processing

### Export Button Disabled?
- The button is always enabled
- If it doesn't work, check storage space and permissions

## Related Actions

From the same screen, you can also:
- **View Book**: Tap anywhere on the card (except buttons) to open the book
- **Edit Book**: Tap the blue edit button (✏️)
- **Delete Book**: Tap the red delete button (🗑️)
- **Add New Book**: Tap the "Buku Kas Baru" button at the bottom
- **Settings**: Tap the settings icon (⚙️) in the top right

## Tips

💡 **Pro Tips**:
- Export regularly to backup your data
- Export before making major changes
- Share exported files via email or cloud storage
- Keep exported files for record keeping
- Use Excel to create additional analysis and charts
