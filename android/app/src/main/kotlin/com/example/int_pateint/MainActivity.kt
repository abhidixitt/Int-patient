package com.example.int_pateint

import android.app.Activity
import android.content.Intent
import com.tom_roush.pdfbox.android.PDFBoxResourceLoader
import com.tom_roush.pdfbox.pdmodel.PDDocument
import com.tom_roush.pdfbox.pdmodel.PDPageContentStream
import com.tom_roush.pdfbox.multipdf.LayerUtility
import com.tom_roush.pdfbox.multipdf.PDFMergerUtility
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.util.UUID
import org.json.JSONObject

class MainActivity : FlutterActivity() {
    private var pending: MethodChannel.Result? = null
    private var bytes: ByteArray? = null
    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        PDFBoxResourceLoader.init(applicationContext)
        MethodChannel(engine.dartExecutor.binaryMessenger, "int_pateint/pdf").setMethodCallHandler { call, result ->
            when (call.method) {
                "archiveAdd" -> try {
                    val folder = File(filesDir, "generated_pdfs").apply { mkdirs() }
                    val id = UUID.randomUUID().toString()
                    val pdf = File(folder, "$id.pdf")
                    val temp = File(folder, "$id.tmp")
                    try {
                        temp.writeBytes(call.argument<ByteArray>("bytes")!!)
                        check(temp.renameTo(pdf)) { "Could not store PDF" }
                        val entry = JSONObject().put("id", id).put("name", call.argument<String>("name"))
                            .put("createdAt", System.currentTimeMillis()).put("size", pdf.length())
                        val metadataTemp = File(folder, "$id.json.tmp")
                        metadataTemp.writeText(entry.toString())
                        check(metadataTemp.renameTo(File(folder, "$id.json"))) { "Could not store PDF details" }
                        result.success(entry.toString())
                    } catch (e: Exception) { temp.delete(); pdf.delete(); File(folder, "$id.json").delete(); File(folder, "$id.json.tmp").delete(); throw e }
                } catch (e: Exception) { result.error("ARCHIVE", "Could not keep this PDF on the device. Check available storage and try again.", null) }
                "archiveList" -> try {
                    val folder = File(filesDir, "generated_pdfs")
                    val entries = folder.listFiles()?.filter { it.extension == "json" && File(folder, "${it.nameWithoutExtension}.pdf").exists() }
                        ?.map { it.readText() } ?: emptyList<String>()
                    result.success(entries)
                } catch (e: Exception) { result.error("ARCHIVE", "Could not read saved PDFs. Try again.", null) }
                "archiveRead", "archiveDelete" -> try {
                    val id = call.argument<String>("id")!!
                    require(Regex("[a-f0-9-]{36}").matches(id)) { "Invalid PDF identifier" }
                    val folder = File(filesDir, "generated_pdfs")
                    val pdf = File(folder, "$id.pdf")
                    if (call.method == "archiveRead") { result.success(pdf.readBytes()) }
                    else {
                        check(!pdf.exists() || pdf.delete()) { "Could not delete PDF" }
                        File(folder, "$id.json").delete()
                        result.success(true)
                    }
                } catch (e: Exception) { result.error("ARCHIVE", "Saved PDF could not be opened or deleted. Try again.", null) }
                "inspectTest" -> {
                    if ((applicationInfo.flags and android.content.pm.ApplicationInfo.FLAG_DEBUGGABLE) == 0) { result.notImplemented() }
                    else try {
                        val input = call.argument<ByteArray>("bytes")!!
                        val artifact = call.argument<String>("artifact")
                        if (artifact != null && Regex("qa-[a-z0-9-]+").matches(artifact)) {
                            File(getExternalFilesDir(null), "$artifact.pdf").writeBytes(input)
                        }
                        PDDocument.load(input).use { doc ->
                            val stripper = com.tom_roush.pdfbox.text.PDFTextStripper()
                            result.success(mapOf("pages" to doc.numberOfPages, "text" to stripper.getText(doc)))
                        }
                    } catch (e: Exception) { result.error("TEST", e.message, null) }
                }
                "compose" -> try {
                    val args = call.arguments as Map<*, *>
                    val documents = mutableListOf<PDDocument>()
                    try {
                        fun load(key: String): PDDocument { val d = PDDocument.load(args[key] as ByteArray); documents.add(d); require(d.numberOfPages == 1) { "$key must contain exactly one page" }; return d }
                        val brochure = load("brochure"); val template = load("template"); val overlay = load("overlay"); val profile = load("profile")
                        val bank = load("bank"); val bankOverlay = load("bankOverlay")
                        val form = LayerUtility(template).importPageAsForm(overlay, 0)
                        PDPageContentStream(template, template.getPage(0), PDPageContentStream.AppendMode.APPEND, true, true).use { it.drawForm(form) }
                        val bankForm = LayerUtility(bank).importPageAsForm(bankOverlay, 0)
                        PDPageContentStream(bank, bank.getPage(0), PDPageContentStream.AppendMode.APPEND, true, true).use { it.drawForm(bankForm) }
                        PDDocument().use { output ->
                            val merger = PDFMergerUtility()
                            listOf(brochure, template, bank, profile).forEach { merger.appendDocument(output, it) }
                            output.documentInformation = com.tom_roush.pdfbox.pdmodel.PDDocumentInformation()
                            val stream = ByteArrayOutputStream(); output.save(stream); result.success(stream.toByteArray())
                        }
                    } finally { documents.forEach { it.close() } }
                } catch (e: Exception) { result.error("PDF", e.message, null) }
                "save" -> {
                    if (pending != null) { result.error("BUSY", "Save already open", null) }
                    else {
                        bytes = call.argument<ByteArray>("bytes"); pending = result
                        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply { addCategory(Intent.CATEGORY_OPENABLE); type = "application/pdf"; putExtra(Intent.EXTRA_TITLE, call.argument<String>("name")) }
                        startActivityForResult(intent, 42)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == 42) {
            try {
                if (resultCode == Activity.RESULT_OK && data?.data != null) {
                    contentResolver.openOutputStream(data.data!!)?.use { it.write(bytes!!) } ?: error("Destination unavailable")
                    pending?.success(true)
                } else pending?.success(false)
            } catch (e: Exception) { pending?.error("SAVE", e.message, null) }
            finally { pending = null; bytes = null }
        }
    }
}
