#include <Cocoa/Cocoa.h>
#include <string.h>
#include <stdio.h>
#include "OCroutines.h"
#include "GroupItem.h"
#include "GroupRules.h"
#include "Stylish.h"
#include "GroupDraw.h"
#include "GroupMain.h"
#include "groups.h"

/*******************************************************************************
	main
*******************************************************************************/
int main(int argc, char **argv)
{
GroupMain 	*crap = new GroupMain();
char 		*name = argv[1];
	if ( name )
		{
		GroupItem 	*boot = crap->bootstrapper();
		GroupItem 	*source = new GroupItem(name);
		::loadInputFromFile(source);
		::parseOnFloor(boot);
		/*  abandonedRun  THE OUTERMOST BOUNDARY. A refusal still standing here means the
		abandonedRun  rest of the file was never parsed -- say so, and exit 3 (below).
		abandonedRun    ruleActions.reportRunAbandoned  */
		::reportRunAbandoned(name);
		
		/*  windowsLoop a script that ends without stop() ends here: the same loop (guiHost.mm, windows stroke 4)  */
		void windowsRunAtEnd();
		windowsRunAtEnd();
		/*  exitStatus a run that ended ABANDONED exits 3, one that reached its end with a refusal in it exits 4 (Tony, 2026-12-11 10:28): 0 is a clean run, 2 could not open the file  */
		return runExitStatus();
		
		}
}

void groups::run()
{
	return;
}
