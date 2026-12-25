package org.lineageos.oppo.imsinit;

import android.app.Service;
import android.content.Context;
import android.content.Intent;
import android.os.IBinder;
import android.telephony.PhoneStateListener;
import android.telephony.ServiceState;
import android.telephony.TelephonyManager;
import android.util.Log;

import com.android.ims.ImsManager;

public class PhoneStateService extends Service {
    private static final String LOG_TAG = "ImsInit";
    private static ServiceState sLastState = null;
    private static boolean sToggledThisBoot = false;
    private TelephonyManager mTelephonyManager;
    private PhoneStateListener mPhoneStateListener;

    private void handleServiceStateChanged(ServiceState serviceState) {
        if (serviceState == null) {
            return;
        }
        Log.i(LOG_TAG, "handleServiceStateChanged");
        if (!sToggledThisBoot
                && (sLastState == null || sLastState.getDataRegState() != ServiceState.STATE_IN_SERVICE)
                && serviceState.getDataRegState() == ServiceState.STATE_IN_SERVICE) {
            sToggledThisBoot = true;
            if (ImsManager.isEnhanced4gLteModeSettingEnabledByUser(this)) {
                Log.i(LOG_TAG, "VoLTE enabled, toggling it off and back on to initialize MTK IMS");
                ImsManager.setEnhanced4gLteModeSetting(this, false);
                new Thread(() -> {
                    try {
                        Thread.sleep(1500);
                    } catch (InterruptedException e) {
                        // Ignore
                    }
                    ImsManager.setEnhanced4gLteModeSetting(this, true);
                }).start();
            }
        }

        sLastState = serviceState;
    }

    @Override
    public void onCreate() {
        mTelephonyManager = (TelephonyManager) getSystemService(Context.TELEPHONY_SERVICE);
        mPhoneStateListener = new PhoneStateListener() {
            @Override
            public void onServiceStateChanged(ServiceState serviceState) {
                handleServiceStateChanged(serviceState);
            }
        };
    }

    @Override
    public int onStartCommand(Intent intent, int flags, int startId) {
        if (mTelephonyManager != null) {
            // Handle latest state at start
            handleServiceStateChanged(mTelephonyManager.getServiceState());
            mTelephonyManager.listen(mPhoneStateListener, PhoneStateListener.LISTEN_SERVICE_STATE);
        }
        return START_STICKY;
    }

    @Override
    public IBinder onBind(Intent intent) {
        return null;
    }

    @Override
    public void onDestroy() {
        if (mTelephonyManager != null && mPhoneStateListener != null) {
            mTelephonyManager.listen(mPhoneStateListener, PhoneStateListener.LISTEN_NONE);
        }
    }
}

