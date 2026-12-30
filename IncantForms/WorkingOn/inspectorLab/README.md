# kant Inspector · scratch trial

From Groups with the new folder at IncantForms/WorkingOn/inspectorLab, run

    incant IncantForms/WorkingOn/inspectorLab/demo

The normal window run expects INCANT_NOVIEW to be unset. In PDF mode the target is IncantForms/PDF/Chati.pdf.

Select a branch to expand or fold it. Each branch shows attributes first in burnt orange, followed by members in dark teal. Both share the same indentation. A triangle after a field toggles its list. Leaves are unmarked. Select a reference arrow row to follow it. The top buttons change the inspected root. Use Next and Previous for pages of 16 rows.

* drawText · words is a reading specimen. Open resolveLook → walkParents → findFont. Choose Next for the last two lines of its code. Code rows print only their indented text. Their line identifiers remain internal.
* drawText · live action is the real Utilities field. Follow the this reference. A reference opens only on demand. The trial caps depth at 20 steps.
* Inspector itself reads a snapshot taken before the first row was populated so the form cannot echo its own changing text.

To inspect a different field, change the argument to inspect in demo. Call it after loading the desired definitions. The source buttons are examples. There is no editing or execution of the selected word. The walker reads attributes and members, not internal properties.

The prepared words file is included. importWords.py is only a build helper for the trusted drawText.words specimen. It turns the indented outline into kant definitions, supplies sourceLine attributes, breaks long source lines into display pieces, and renders // as ¶ to avoid comment scanning. No Python is needed to run Inspector.

For the offscreen test run

    INCANT_NOVIEW=1 incant IncantForms/WorkingOn/inspectorLab/testClicks

Look for 14 onClick firings, the four findFont statements, the live this reference and inspectorLab as the root. No engine, utilities or original Inspector edits are required.
