//
// TimerDataField Data Field
// A timer datafield that displays elapsed time in MM:SS format
//

import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

//! Main application class
class TimerDataFieldApp extends Application.AppBase {

    //! Constructor
    public function initialize() {
        AppBase.initialize();
    }

    //! Return the initial view
    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        var view = new TimerDataFieldView();
        var delegate = new TimerInputDelegate(view);
        return [view, delegate];
    }
}

//! Application entry point
function getApp() as Application.AppBase {
    return Application.getApp();
}