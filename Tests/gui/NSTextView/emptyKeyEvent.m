/* A key event with no characters (a dead key on a German or French layout,
   Henkan, the Mac's かな and 英数 keys: the X11 and NextBSD backends send
   these) leaves a text view's text and selection alone.  The standard input
   manager used to insert its characters, "", which replaced the selection.
   Typing an ordinary key afterwards still works. */
#include "Testing.h"

#include <Foundation/NSArray.h>
#include <Foundation/NSAutoreleasePool.h>
#include <Foundation/NSGeometry.h>
#include <Foundation/NSString.h>

#include <AppKit/NSApplication.h>
#include <AppKit/NSEvent.h>
#include <AppKit/NSTextView.h>
#include <AppKit/NSWindow.h>

static NSEvent *
keyEvent(NSWindow *w, NSString *chars, unsigned short keyCode)
{
  return [NSEvent keyEventWithType: NSKeyDown
			  location: NSZeroPoint
		     modifierFlags: 0
			 timestamp: 0
		      windowNumber: [w windowNumber]
			   context: nil
			characters: chars
       charactersIgnoringModifiers: chars
			 isARepeat: NO
			   keyCode: keyCode];
}

int
main(int argc, char **argv)
{
  NSAutoreleasePool *arp = [NSAutoreleasePool new];
  NSTextView *tv;
  NSWindow *w;
  NSRange sel;

  START_SET("NSTextView key events with no characters")

  NS_DURING
    {
      [NSApplication sharedApplication];
    }
  NS_HANDLER
    {
      if ([[localException name] isEqualToString: NSInternalInconsistencyException])
        SKIP("It looks like GNUstep backend is not yet installed")
    }
  NS_ENDHANDLER

  tv = AUTORELEASE([[NSTextView alloc]
    initWithFrame: NSMakeRect(0, 0, 200, 100)]);
  [tv setEditable: YES];
  w = AUTORELEASE([[NSWindow alloc]
    initWithContentRect: NSMakeRect(0, 0, 220, 120)
	      styleMask: NSTitledWindowMask
		backing: NSBackingStoreBuffered
		  defer: NO]);
  [[w contentView] addSubview: tv];

  [tv insertText: @"hello world"];
  [tv setSelectedRange: NSMakeRange(6, 5)];

  /* A dead key (keyCode 21 is the XKB code of the German ´ key). */
  [tv interpretKeyEvents: [NSArray arrayWithObject: keyEvent(w, @"", 21)]];
  PASS_EQUAL([tv string], @"hello world",
    "a key event with no characters leaves the text alone");
  sel = [tv selectedRange];
  PASS(sel.location == 6 && sel.length == 5,
    "and leaves the selection alone");

  /* Henkan (XKB keycode 100), as the NextBSD backend sends it. */
  [tv interpretKeyEvents: [NSArray arrayWithObject: keyEvent(w, @"", 100)]];
  PASS_EQUAL([tv string], @"hello world",
    "Henkan with no characters leaves the text alone");

  /* An ordinary key still replaces the selection. */
  [tv interpretKeyEvents: [NSArray arrayWithObject: keyEvent(w, @"x", 53)]];
  PASS_EQUAL([tv string], @"hello x",
    "a key with characters still types over the selection");

  END_SET("NSTextView key events with no characters")

  [arp release];
  return 0;
}
