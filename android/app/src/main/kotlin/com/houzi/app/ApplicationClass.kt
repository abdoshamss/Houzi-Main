package com.houzi.app

import android.app.Application

class ApplicationClass : Application() {

    override fun onCreate() {
        super.onCreate()
    }

    companion object {
        var pushAdditionalData : String? = null
    }
}
