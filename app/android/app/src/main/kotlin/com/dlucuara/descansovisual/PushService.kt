package com.dlucuara.descansovisual

import com.google.firebase.messaging.FirebaseMessagingService
import com.google.firebase.messaging.RemoteMessage
import org.json.JSONException
import org.json.JSONObject

/** Receives pushes sent by the user's other devices (ADR 0007). */
class PushService : FirebaseMessagingService() {
    override fun onMessageReceived(message: RemoteMessage) {
        val plan = message.data["plan"] ?: return
        val payload = try {
            JSONObject(plan)
        } catch (e: JSONException) {
            return
        }
        BreakPush.handle(applicationContext, payload, message.data["sender"])
    }

    override fun onNewToken(token: String) {
        // The app uploads the current token on its next sync.
    }
}
