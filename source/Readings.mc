import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.UserProfile;

//! What the face shows besides the time, read from the watch each time it's
//! drawn. Some of it can be missing: there's no heart rate with the watch
//! off the wrist, and no VO2 max until the watch has worked one out from
//! runs outdoors with heart rate. That's null.
(:live)
module Readings {
    //! Live while the wrist sensor has a reading, otherwise the last sample
    //! in the watch's heart rate history.
    function heartRate() as Number? {
        var info = Activity.getActivityInfo();
        if (info != null && info.currentHeartRate != null) {
            return info.currentHeartRate;
        }
        var sample = ActivityMonitor.getHeartRateHistory(1, true).next();
        if (sample != null && sample.heartRate != ActivityMonitor.INVALID_HR_SAMPLE) {
            return sample.heartRate;
        }
        return null;
    }

    //! Running VO2 max, as the watch's Performance Stats have it.
    function vo2Max() as Number? {
        return UserProfile.getProfile().vo2maxRunning;
    }

    function steps() as Number {
        var steps = ActivityMonitor.getInfo().steps;
        return steps != null ? steps : 0;
    }

    function stepGoal() as Number? {
        return ActivityMonitor.getInfo().stepGoal;
    }

    //! 0 to 100
    function battery() as Number {
        return Math.round(System.getSystemStats().battery).toNumber();
    }

    function charging() as Boolean {
        return System.getSystemStats().charging;
    }
}
