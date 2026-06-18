package com.netguard.netguard

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Intent
import android.net.VpnService
import android.os.Build
import android.os.ParcelFileDescriptor
import java.io.FileInputStream
import java.io.FileOutputStream
import java.nio.ByteBuffer
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicLong
import kotlinx.coroutines.*

class NetGuardVpnService : VpnService() {
    private var vpnInterface: ParcelFileDescriptor? = null
    private var inputStream: FileInputStream? = null
    private var outputStream: FileOutputStream? = null
    private val serviceScope = CoroutineScope(Dispatchers.IO + SupervisorJob())
    private val isRunningFlag = AtomicBoolean(false)

    override fun onCreate() {
        super.onCreate()
        createNotificationChannel()
        startForeground(NOTIFICATION_ID, createNotification())
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (!isRunningFlag.get()) startVpn()
        return START_STICKY
    }

    override fun onDestroy() {
        stopVpn()
        serviceScope.cancel()
        super.onDestroy()
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID, "NetGuard VPN",
                NotificationManager.IMPORTANCE_LOW
            ).apply { description = "NetGuard ad blocker is running" }
            getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
        }
    }

    private fun createNotification(): Notification {
        val intent = PendingIntent.getActivity(
            this, 0, Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )
        val builder = Notification.Builder(this, CHANNEL_ID)
            .setContentTitle("NetGuard Active")
            .setContentText("Blocking ads across all apps")
            .setSmallIcon(android.R.drawable.ic_lock_idle_lock)
            .setContentIntent(intent)
            .setOngoing(true)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) builder.setChannelId(CHANNEL_ID)
        return builder.build()
    }

    private fun startVpn() {
        val builder = Builder().apply {
            setSession("NetGuard")
            setMtu(1500)
            addAddress("10.0.0.2", 32)
            addRoute("0.0.0.0", 0)
            addDnsServer("8.8.8.8")
            setBlocking(true)
        }

        try {
            vpnInterface = builder.establish()
            if (vpnInterface != null) {
                isRunning = true
                isRunningFlag.set(true)
                inputStream = FileInputStream(vpnInterface!!.fileDescriptor)
                outputStream = FileOutputStream(vpnInterface!!.fileDescriptor)
                serviceScope.launch { processPackets() }
            }
        } catch (e: Exception) {
            e.printStackTrace()
            stopSelf()
        }
    }

    private fun stopVpn() {
        isRunning = false
        isRunningFlag.set(false)
        try { inputStream?.close() } catch (_: Exception) {}
        try { outputStream?.close() } catch (_: Exception) {}
        try { vpnInterface?.close() } catch (_: Exception) {}
        inputStream = null; outputStream = null; vpnInterface = null
    }

    private suspend fun processPackets() {
        val buffer = ByteBuffer.allocate(65535)
        while (isRunningFlag.get()) {
            try {
                buffer.clear()
                val length = inputStream!!.read(buffer.array())
                if (length < 0) break
                buffer.limit(length)
                buffer.position(0)

                val packet = parseIpPacket(buffer) ?: continue
                when (packet.protocol) {
                    17 -> handleUdp(packet)
                    6 -> handleTcp(packet)
                    else -> writePacket(packet.data)
                }
            } catch (_: Exception) { if (isRunningFlag.get()) return }
        }
    }

    private suspend fun handleUdp(packet: IpPacket) {
        val udp = packet.payload
        if (udp == null || udp.remaining() < 8) { writePacket(packet.data); return }
        val dstPort = (udp.getShort(2).toInt()) and 0xFFFF
        if (dstPort == 53) handleDns(packet, udp) else { writePacket(packet.data); allowedCount.incrementAndGet() }
    }

    private suspend fun handleTcp(packet: IpPacket) {
        val tcp = packet.payload
        if (tcp == null || tcp.remaining() < 2) { writePacket(packet.data); return }
        val dstPort = ((tcp.get(0).toInt() and 0xFF) shl 8) or (tcp.get(1).toInt() and 0xFF)
        if (dstPort == 53) handleDns(packet, tcp) else { writePacket(packet.data); allowedCount.incrementAndGet() }
    }

    private suspend fun handleDns(packet: IpPacket, transport: ByteBuffer) {
        try {
            val pos = transport.position()
            val hdr = ByteArray(12)
            transport.get(hdr)
            transport.position(pos)

            val qdcount = ((hdr[4].toInt() and 0xFF) shl 8) or (hdr[5].toInt() and 0xFF)
            if (qdcount == 0) { writePacket(packet.data); return }

            val dnsData = ByteArray(transport.remaining())
            transport.get(dnsData)

            val domain = extractDomain(dnsData, 12)
            if (domain != null && isBlocked(domain)) {
                blockedCount.incrementAndGet()
                return
            }
            writePacket(packet.data)
            allowedCount.incrementAndGet()
        } catch (_: Exception) { writePacket(packet.data) }
    }

    private fun extractDomain(data: ByteArray, off: Int): String? {
        var pos = off
        val parts = mutableListOf<String>()
        while (pos < data.size) {
            val len = data[pos].toInt() and 0xFF
            if (len == 0) break
            if (len and 0xC0 == 0xC0) {
                val ptr = ((len and 0x3F) shl 8) or (data[pos + 1].toInt() and 0xFF)
                parts.add(extractDomain(data, ptr) ?: return null)
                return parts.joinToString(".")
            }
            pos++
            if (pos + len > data.size) return null
            parts.add(String(data, pos, len, Charsets.UTF_8))
            pos += len
        }
        return parts.joinToString(".")
    }

    private fun isBlocked(domain: String): Boolean {
        val lower = domain.lowercase()
        if (blocklist[lower] == true) return true
        var idx = lower.indexOf('.')
        while (idx >= 0) {
            if (blocklist[lower.substring(idx)] == true) return true
            idx = lower.indexOf('.', idx + 1)
        }
        return false
    }

    private fun writePacket(data: ByteBuffer) {
        try {
            val len = data.remaining()
            outputStream!!.write(data.array(), data.arrayOffset() + data.position(), len)
            outputStream!!.flush()
        } catch (_: Exception) {}
    }

    private fun parseIpPacket(buf: ByteBuffer): IpPacket? {
        if (buf.remaining() < 20) return null
        val version = (buf.get(0).toInt() shr 4) and 0xF
        if (version != 4) return null
        val ihl = buf.get(0).toInt() and 0xF
        val hdrLen = ihl * 4
        if (buf.remaining() < hdrLen) return null
        val protocol = buf.get(9).toInt() and 0xFF
        buf.position(hdrLen)
        val payload = ByteBuffer.allocate(buf.remaining())
        payload.put(buf)
        payload.flip()
        buf.position(0)
        val data = ByteBuffer.allocate(buf.remaining())
        data.put(buf)
        data.flip()
        return IpPacket(protocol, payload, data)
    }

    private data class IpPacket(val protocol: Int, val payload: ByteBuffer, val data: ByteBuffer)

    companion object {
        private const val CHANNEL_ID = "netguard_vpn_channel"
        private const val NOTIFICATION_ID = 1

        var isRunning = false
            internal set
        val blockedCount = AtomicLong(0)
        val allowedCount = AtomicLong(0)
        private val blocklist = ConcurrentHashMap<String, Boolean>()

        fun updateBlocklist(domains: List<String>) {
            blocklist.clear()
            domains.forEach { blocklist[it.lowercase()] = true }
        }

        fun clearStats() {
            blockedCount.set(0)
            allowedCount.set(0)
        }
    }
}
