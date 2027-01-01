package app.leddisplay.protocol

import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertThrows
import org.junit.Test

class FramingTest {
    @Test
    fun oneBytePerCharacterAndCrLf() {
        assertArrayEquals(byteArrayOf('H'.code.toByte(), 'i'.code.toByte(), 0x0D, 0x0A), Framing.encode("Hi"))
    }

    @Test
    fun wholePrintableAsciiRangeIsAccepted() {
        val all = (0x20..0x7E).map { it.toChar() }.joinToString("")
        assertArrayEquals(
            (0x20..0x7E).map { it.toByte() }.toByteArray() + byteArrayOf(13, 10),
            Framing.encode(all),
        )
    }

    @Test
    fun rejectsWhatTheFontDoesNotHave() {
        for (bad in listOf("é", "ș", "€", "\n", "\r", "\t", "\u007F", "\u0000", "❤", "🙂")) {
            assertThrows(bad, IllegalArgumentException::class.java) { Framing.encode("a$bad") }
        }
    }

    @Test
    fun neverMoreThan225Bytes() {
        assertEquals(225, Framing.encode("a".repeat(223)).size)
        assertThrows(IllegalArgumentException::class.java) { Framing.encode("a".repeat(224)) }
        assertThrows(IllegalArgumentException::class.java) { Framing.encode("") }
    }

    @Test
    fun chunksKeepEveryByteInOrder() {
        for (length in listOf(1, 18, 19, 38, 199, 223)) {
            val bytes = Framing.encode(CharArray(length) { 'a' + it % 26 }.concatToString())
            val chunks = Framing.chunks(bytes, 20)
            assertEquals((bytes.size + 19) / 20, chunks.size)
            assertEquals(true, chunks.all { it.size in 1..20 })
            assertArrayEquals(bytes, chunks.reduce(ByteArray::plus))
        }
    }

    @Test
    fun lineEndingMaySplitAcrossChunks() {
        val chunks = Framing.chunks(Framing.encode("a".repeat(19)), 20)
        assertEquals(0x0D.toByte(), chunks[0].last())
        assertArrayEquals(byteArrayOf(0x0A), chunks[1])
    }
}
