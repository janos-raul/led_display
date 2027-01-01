package app.leddisplay.protocol

import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.test.currentTime
import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

@OptIn(ExperimentalCoroutinesApi::class)
class SenderTest {
    @Test
    fun eachChunkWaitsForThePreviousWrite() = runTest {
        var writing = false
        val written = mutableListOf<ByteArray>()
        val sender = Sender(20, 20) {
            assertFalse("write started before the last one completed", writing)
            writing = true
            delay(50)
            written += it
            writing = false
        }
        val body = "ln1,l,20," + "x".repeat(199)
        launch { sender.send(Outgoing.text(body)) }.join()

        assertEquals(listOf(20), written.dropLast(1).map { it.size }.distinct())
        assertArrayEquals(Framing.encode(body), written.reduce(ByteArray::plus))
    }

    @Test
    fun gapAfterTextCoversTheSlowestEepromWrite() = runTest {
        val sender = Sender(Int.MAX_VALUE, 0) {}
        sender.send(Outgoing.text("lnu,t,Hi"))
        assertEquals(Outgoing.TEXT_GAP_MS, currentTime)

        // 2 settings + 199 characters + 0D, 26368 cycles each, 8 MHz oscillator running 10 % slow.
        val worstCaseMs = (2 + 199 + 1) * 26368 / (8000.0 * 0.9)
        assertTrue("$worstCaseMs ms", Outgoing.TEXT_GAP_MS > worstCaseMs * 1.25)
    }
}
