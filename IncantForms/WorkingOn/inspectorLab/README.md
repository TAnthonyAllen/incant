# kant Inspector · live source trial

From Groups run

    incant IncantForms/WorkingOn/inspectorLab/demo

Leave INCANT_NOVIEW unset for a window. PDF mode refreshes IncantForms/PDF/Chati.pdf.

The source button reads the loaded Utilities action. Open sourceHeld to see Clod’s note in blue and the code below it. Expand imageText and page forward twice to reach the font lookup. The field button shows attributes and members of the same action. Follow this to see a reference. The third button inspects a snapshot of Inspector before its own rows were filled.

For another multiline action, pass it to inspectBody in demo. Use inspect for a field tree. The three top buttons remain shortcuts. Read the notes below bail in inspector for the folding convention and its limits.

    INCANT_NOVIEW=1 incant IncantForms/WorkingOn/inspectorLab/testClicks
    incant IncantForms/WorkingOn/inspectorLab/testHeading

The first exercises 14 offscreen clicks. The second prints the tree for a small action with explicit headings, including findFont. Neither needs a generated field file.
