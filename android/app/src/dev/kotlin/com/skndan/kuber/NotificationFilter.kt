package com.skndan.kuber

object NotificationFilter {
    val paymentApps = linkedMapOf(
        "com.google.android.apps.nbu.paisa.user" to "Google Pay",
        "com.phonepe.app" to "PhonePe",
        "net.one97.paytm" to "Paytm",
        "in.org.npci.upiapp" to "BHIM",
        "com.dreamplug.androidapp" to "CRED",
        "money.super.payments" to "super.money",
        "com.naviapp" to "Navi",
        "com.fampay.in" to "FamApp",
        "com.sbi.upi" to "BHIM SBI Pay",
        "com.hdfcbank.payzapp" to "PayZapp",
        "com.sbi.lotusintouch" to "YONO SBI",
        "com.csam.icici.bank.imobile" to "ICICI iMobile",
        "com.hdfcbank.android.now" to "HDFC Bank",
        "com.snapwork.hdfc" to "HDFC Bank (old)",
        "com.axis.mobile" to "Axis Mobile",
        "com.kotak811mobilebankingapp.instantsavingsupiscanandpayrecharge" to "Kotak Bank",
        "com.msf.kbank.mobile" to "Kotak Bank (old)",
        "com.bankofbaroda.bobworlddmb" to "bob World",
        "com.bankofbaroda.mconnect" to "bob World (old)",
        "com.Version1" to "PNB ONE",
        "com.canarabank.mobility" to "Canara ai1",
        "com.idfcfirstbank.optimus" to "IDFC FIRST Bank",
        "com.indusind.indie" to "IndusInd Bank",
        "com.fedmobile" to "FedMobile",
    )

    val emailApps = linkedMapOf(
        "com.google.android.gm" to "Gmail",
        "com.microsoft.office.outlook" to "Outlook",
        "com.samsung.android.email.provider" to "Samsung Email",
    )

    val apps: Map<String, String> = paymentApps + emailApps

    // Matches a code next to the word OTP, so alerts ending "never share your OTP" are kept.
    private val otp = Regex(
        """\b(otp|one[- ]time pass(word|code)|verification code)\b[^\d]{0,40}\b\d{4,8}\b|\b\d{4,8}\b\s+is\s+(your|the)\b.{0,30}\b(otp|code|password)\b""",
        RegexOption.IGNORE_CASE,
    )
    private val bankSender = Regex(
        """bank|alert|hdfc|icici|\bsbi\b|axis|kotak|idfc|indusind|baroda|\bpnb\b|canara|federal|paytm|phonepe""",
        RegexOption.IGNORE_CASE,
    )
    private val payment = Regex(
        """\b(debited|credited|spent|paid|payment|transaction|txn|upi|sent|received)\b""",
        RegexOption.IGNORE_CASE,
    )

    fun isRedacted(title: String, text: String, hiddenText: String): Boolean =
        (title.isBlank() && text.isBlank()) || text.trim().equals(hiddenText, ignoreCase = true)

    fun shouldKeep(pkg: String, title: String, text: String, hiddenText: String): Boolean {
        if (pkg !in apps) return false
        if (isRedacted(title, text, hiddenText)) return true
        if (otp.containsMatchIn("$title $text")) return false
        if (pkg in emailApps) return bankSender.containsMatchIn(title) && payment.containsMatchIn(text)
        return true
    }
}
