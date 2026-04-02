//
// TimerDataField View
// A timer datafield that displays elapsed time in MM:SS format
// Single tap: toggle between running and paused
// Double tap: reset to 00:00
//

import Toybox.Activity;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

//! Input delegate for handling tap events
class TimerInputDelegate extends WatchUi.BehaviorDelegate {

    private var _parentView;

    public function initialize(parentView) {
        BehaviorDelegate.initialize();
        _parentView = parentView;
    }

    //! Handle tap events
    public function onTap(evt as ClickEvent) as Boolean {
        var coords = evt.getCoordinates();
        _parentView.handleTap(coords);
        return true;
    }
}

//! Main data field view class
class TimerDataFieldView extends WatchUi.DataField {

    // Timer state
    private var _isRunning as Boolean;
    private var _elapsedSeconds as Number;  // elapsed time in seconds

    // Double-tap detection - uses System.getTimer() for millisecond precision
    private var _lastTapTime as Number;     // timestamp when last tap occurred (milliseconds)
    private var _tapTimeValid as Boolean;   // Whether a single tap is still valid

    // Display formatting
    private var _formatTime as String;

    //! Constructor
    public function initialize() {
        DataField.initialize();

        // Initialize timer state
        _isRunning = false;
        _elapsedSeconds = 0;
        _lastTapTime = 0;
        _tapTimeValid = false;
        _formatTime = "00:00";
    }

    //! Called once when layout is first determined
    public function onLayout(dc as Dc) as Void {
        // Layout is handled automatically for data fields
    }

    //! Handle tap events from the delegate
    public function handleTap(coords as Array<Number>) as Void {
        var currentTime = System.getTimer();

        // If we're already in a valid tap window, this is a potential double tap
        if (_tapTimeValid) {
            // Check if this is within the double-tap window (within 500ms = 0.5 second)
            if ((currentTime - _lastTapTime) <= 500) {
                // Double tap detected - reset timer
                resetTimer();
            } else {
                // Too late for double tap - treat as single tap
                toggleTimer();
                // Complete the single tap
                _tapTimeValid = false;
            }
        } else {
            // First tap - immediately toggle timer, then set up double-tap window
            toggleTimer();
            _tapTimeValid = true;
            _lastTapTime = currentTime;
        }
    }

    //! Called periodically by the system to update calculations
    public function compute(info as Activity.Info) as Void {
        // Check if the tap time window has expired (500ms = 0.5 second)
        if (_tapTimeValid) {
            var currentTime = System.getTimer();
            if ((currentTime - _lastTapTime) > 500) {
                // Time expired - reset tap window
                _tapTimeValid = false;
            }
        }

        // Increment elapsed time when running (compute() called once per second)
        if (_isRunning) {
            _elapsedSeconds += 1;
        }

        _formatTime = formatTime(_elapsedSeconds);
    }

    //! Format seconds to MM:SS
    private function formatTime(seconds as Number) as String {
        var minutes = Math.floor(seconds / 60);
        var secs = Math.floor(seconds % 60);
        return formatNumber(minutes, 2) + ":" + formatNumber(secs, 2);
    }

    private function formatNumber(num as Number, digits as Number) as String {
        var str = num.format("%d");
        while (str.length() < digits) {
            str = "0" + str;
        }
        return str;
    }

    private function toggleTimer() as Void {
        _isRunning = !_isRunning;
    }

    private function resetTimer() as Void {
        _isRunning = false;
        _elapsedSeconds = 0;
        _lastTapTime = 0;
        _tapTimeValid = false;
        _formatTime = "00:00";
    }

    //! Called by the system to render the data field
    public function onUpdate(dc as Dc) as Void {
        // Get background color and set contrasting foreground
        var bgColor = getBackgroundColor();
        var fgColor = Graphics.COLOR_WHITE;
        if (bgColor == Graphics.COLOR_WHITE) {
            fgColor = Graphics.COLOR_BLACK;
        }

        // Clear the screen
        dc.setColor(fgColor, bgColor);
        dc.clear();

        // Get screen dimensions
        var width = dc.getWidth();
        var height = dc.getHeight();
        var xCenter = width / 2;

        // Draw the timer in large font centered
        dc.setColor(fgColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(xCenter, height / 2 - 2, Graphics.FONT_NUMBER_MILD, _formatTime, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Draw status indicator (running or paused) - positioned above midpoint to avoid cutoff
        var statusText = _isRunning ? "RUNNING" : "PAUSED";
        dc.setColor(fgColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(xCenter, height / 2 + 20, Graphics.FONT_SMALL, statusText, Graphics.TEXT_JUSTIFY_CENTER);
    }
}