package app.sickle

import android.app.DatePickerDialog
import android.app.TimePickerDialog
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.provider.OpenableColumns
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.launch
import org.mozilla.geckoview.AllowOrDeny
import org.mozilla.geckoview.GeckoResult
import org.mozilla.geckoview.GeckoSession
import org.mozilla.geckoview.GeckoSession.PromptDelegate
import org.mozilla.geckoview.GeckoSession.PromptDelegate.PromptResponse
import java.io.File
import java.util.Calendar
import java.util.Locale

class Prompts(
    private val context: Context,
    private val scope: CoroutineScope,
    private val events: () -> PageEvents?,
    private val shown: () -> String?,
    private val hostOf: (String) -> String,
    private val pickFiles: (Array<String>, Boolean, (List<Uri>) -> Unit) -> Unit,
) {
    fun delegate(id: String): PromptDelegate = Delegate(id)

    private inner class Delegate(
        private val id: String,
    ) : PromptDelegate {
        private fun ask(
            kind: PromptKind,
            title: String? = null,
            message: String? = null,
            value: String? = null,
            user: String? = null,
            passwordOnly: Boolean = false,
            choices: List<PromptChoice> = emptyList(),
            answer: (PromptAnswer) -> PromptResponse,
            dismiss: () -> PromptResponse,
        ): GeckoResult<PromptResponse> {
            val result = GeckoResult<PromptResponse>()
            val target = events()
            if (target == null || shown() != id) {
                result.complete(dismiss())
                return result
            }
            val prompt = Prompt(id, hostOf(id), kind, choices, passwordOnly, title, message, value, user)
            scope.launch {
                val reply = runCatching { target.prompt(prompt) }.getOrNull()
                val response = runCatching { if (reply == null || !reply.confirmed) dismiss() else answer(reply) }
                response.getOrNull()?.let(result::complete) ?: result.complete(null)
            }
            return result
        }

        override fun onAlertPrompt(
            session: GeckoSession,
            prompt: PromptDelegate.AlertPrompt,
        ) = ask(
            PromptKind.ALERT,
            prompt.title,
            prompt.message,
            answer = { prompt.dismiss() },
            dismiss = { prompt.dismiss() },
        )

        override fun onButtonPrompt(
            session: GeckoSession,
            prompt: PromptDelegate.ButtonPrompt,
        ) = ask(
            PromptKind.CONFIRM,
            prompt.title,
            prompt.message,
            answer = { prompt.confirm(PromptDelegate.ButtonPrompt.Type.POSITIVE) },
            dismiss = { prompt.confirm(PromptDelegate.ButtonPrompt.Type.NEGATIVE) },
        )

        override fun onTextPrompt(
            session: GeckoSession,
            prompt: PromptDelegate.TextPrompt,
        ) = ask(
            PromptKind.TEXT,
            prompt.title,
            prompt.message,
            prompt.defaultValue,
            answer = { prompt.confirm(it.value.orEmpty()) },
            dismiss = { prompt.dismiss() },
        )

        override fun onAuthPrompt(
            session: GeckoSession,
            prompt: PromptDelegate.AuthPrompt,
        ): GeckoResult<PromptResponse> {
            val options = prompt.authOptions
            val passwordOnly = options.flags and PromptDelegate.AuthPrompt.AuthOptions.Flags.ONLY_PASSWORD != 0
            return ask(
                PromptKind.AUTH,
                prompt.title,
                prompt.message,
                user = options.username,
                passwordOnly = passwordOnly,
                answer = {
                    if (passwordOnly) {
                        prompt.confirm(it.password.orEmpty())
                    } else {
                        prompt.confirm(it.user.orEmpty(), it.password.orEmpty())
                    }
                },
                dismiss = { prompt.dismiss() },
            )
        }

        override fun onChoicePrompt(
            session: GeckoSession,
            prompt: PromptDelegate.ChoicePrompt,
        ): GeckoResult<PromptResponse> {
            val multiple = prompt.type == PromptDelegate.ChoicePrompt.Type.MULTIPLE
            return ask(
                if (multiple) PromptKind.MULTIPLE else PromptKind.CHOICE,
                prompt.title,
                prompt.message,
                choices = flatten(prompt.choices),
                answer = {
                    if (multiple) prompt.confirm(it.chosen.toTypedArray()) else prompt.confirm(it.chosen.first())
                },
                dismiss = { prompt.dismiss() },
            )
        }

        override fun onColorPrompt(
            session: GeckoSession,
            prompt: PromptDelegate.ColorPrompt,
        ) = ask(
            PromptKind.COLOR,
            prompt.title,
            value = prompt.defaultValue,
            answer = { prompt.confirm(it.value.orEmpty()) },
            dismiss = { prompt.dismiss() },
        )

        override fun onBeforeUnloadPrompt(
            session: GeckoSession,
            prompt: PromptDelegate.BeforeUnloadPrompt,
        ) = ask(
            PromptKind.LEAVE,
            prompt.title,
            answer = { prompt.confirm(AllowOrDeny.ALLOW) },
            dismiss = { prompt.confirm(AllowOrDeny.DENY) },
        )

        override fun onRepostConfirmPrompt(
            session: GeckoSession,
            prompt: PromptDelegate.RepostConfirmPrompt,
        ) = ask(
            PromptKind.REPOST,
            prompt.title,
            answer = { prompt.confirm(AllowOrDeny.ALLOW) },
            dismiss = { prompt.confirm(AllowOrDeny.DENY) },
        )

        override fun onSharePrompt(
            session: GeckoSession,
            prompt: PromptDelegate.SharePrompt,
        ): GeckoResult<PromptResponse> {
            val text = listOfNotNull(prompt.text, prompt.uri).joinToString("\n")
            val send =
                Intent(Intent.ACTION_SEND)
                    .setType("text/plain")
                    .putExtra(Intent.EXTRA_TEXT, text)
                    .putExtra(Intent.EXTRA_TITLE, prompt.title)
            context.startActivity(Intent.createChooser(send, null))
            return GeckoResult.fromValue(prompt.confirm(PromptDelegate.SharePrompt.Result.SUCCESS))
        }

        override fun onDateTimePrompt(
            session: GeckoSession,
            prompt: PromptDelegate.DateTimePrompt,
        ): GeckoResult<PromptResponse> {
            val result = GeckoResult<PromptResponse>()
            val finish = { value: String? ->
                result.complete(if (value == null) prompt.dismiss() else prompt.confirm(value))
            }
            Picking(context, prompt.type, prompt.defaultValue, finish).start()
            return result
        }

        override fun onFilePrompt(
            session: GeckoSession,
            prompt: PromptDelegate.FilePrompt,
        ): GeckoResult<PromptResponse> {
            val result = GeckoResult<PromptResponse>()
            val types =
                prompt.mimeTypes
                    ?.filter { it.contains('/') }
                    ?.toTypedArray()
                    ?.takeIf { it.isNotEmpty() }
                    ?: arrayOf("*/*")
            val multiple = prompt.type == PromptDelegate.FilePrompt.Type.MULTIPLE
            pickFiles(types, multiple) { picked ->
                val files = picked.mapNotNull(::copied)
                result.complete(
                    when {
                        files.isEmpty() -> prompt.dismiss()
                        multiple -> prompt.confirm(context, files.toTypedArray())
                        else -> prompt.confirm(context, files.first())
                    },
                )
            }
            return result
        }
    }

    private fun flatten(choices: Array<PromptDelegate.ChoicePrompt.Choice>): List<PromptChoice> =
        choices.flatMap { choice ->
            val items = choice.items
            when {
                choice.separator -> {
                    emptyList()
                }

                items != null -> {
                    listOf(PromptChoice(choice.id, choice.label, false, choice.disabled, true)) +
                        flatten(items)
                }

                else -> {
                    listOf(PromptChoice(choice.id, choice.label, choice.selected, choice.disabled, false))
                }
            }
        }

    private fun copied(uri: Uri): Uri? =
        runCatching {
            val folder = File(context.cacheDir, "uploads/${System.nanoTime()}").apply { mkdirs() }
            val file = File(folder, nameOf(uri))
            context.contentResolver.openInputStream(uri)?.use { input ->
                file.outputStream().use { input.copyTo(it) }
            } ?: return null
            Uri.fromFile(file)
        }.getOrNull()

    private fun nameOf(uri: Uri): String =
        context.contentResolver
            .query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
            ?.use { if (it.moveToFirst()) it.getString(0) else null }
            ?.substringAfterLast('/')
            ?.takeIf { it.isNotBlank() }
            ?: "upload"
}

private class Picking(
    private val context: Context,
    private val type: Int,
    private val initial: String?,
    private val done: (String?) -> Unit,
) {
    private val calendar = Calendar.getInstance()
    private var finished = false

    private fun finish(value: String?) {
        if (finished) return
        finished = true
        done(value)
    }

    fun start() {
        when (type) {
            PromptDelegate.DateTimePrompt.Type.TIME -> {
                pickTime { finish(it) }
            }

            PromptDelegate.DateTimePrompt.Type.DATETIME_LOCAL -> {
                pickDate { date ->
                    pickTime { time -> finish("${date}T$time") }
                }
            }

            PromptDelegate.DateTimePrompt.Type.MONTH -> {
                pickDate { finish(it.substring(0, 7)) }
            }

            PromptDelegate.DateTimePrompt.Type.WEEK -> {
                pickDate { finish(week()) }
            }

            else -> {
                pickDate { finish(it) }
            }
        }
    }

    private fun week() =
        String.format(Locale.ROOT, "%04d-W%02d", calendar.get(Calendar.YEAR), calendar.get(Calendar.WEEK_OF_YEAR))

    private fun pickDate(then: (String) -> Unit) {
        initial?.let { text ->
            Regex("""(\d{4})-(\d{2})(?:-(\d{2}))?""").find(text)?.destructured?.let { (y, m, d) ->
                calendar.set(y.toInt(), m.toInt() - 1, d.toIntOrNull() ?: 1)
            }
        }
        DatePickerDialog(context, android.R.style.Theme_DeviceDefault_Dialog, { _, year, month, day ->
            calendar.set(year, month, day)
            then(String.format(Locale.ROOT, "%04d-%02d-%02d", year, month + 1, day))
        }, calendar.get(Calendar.YEAR), calendar.get(Calendar.MONTH), calendar.get(Calendar.DAY_OF_MONTH)).apply {
            setOnCancelListener { finish(null) }
            show()
        }
    }

    private fun pickTime(then: (String) -> Unit) {
        val (hour, minute) =
            initial
                ?.let { Regex("""(\d{2}):(\d{2})""").find(it)?.destructured }
                ?.let { (h, m) -> h.toInt() to m.toInt() }
                ?: (calendar.get(Calendar.HOUR_OF_DAY) to calendar.get(Calendar.MINUTE))
        TimePickerDialog(
            context,
            android.R.style.Theme_DeviceDefault_Dialog,
            { _, h, m ->
                then(String.format(Locale.ROOT, "%02d:%02d", h, m))
            },
            hour,
            minute,
            android.text.format.DateFormat
                .is24HourFormat(context),
        ).apply {
            setOnCancelListener { finish(null) }
            show()
        }
    }
}
