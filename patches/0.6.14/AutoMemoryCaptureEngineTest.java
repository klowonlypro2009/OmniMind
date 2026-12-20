package com.omnimind.app;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertNull;
import static org.junit.Assert.assertNotNull;

import org.junit.Test;

public class AutoMemoryCaptureEngineTest {
    @Test
    public void capturesDurablePreference() {
        AutoMemoryCaptureEngine.Candidate candidate =
                AutoMemoryCaptureEngine.extract("I prefer step-by-step explanations when learning new topics.");
        assertNotNull(candidate);
        assertEquals("Personal", candidate.category);
        assertEquals("Preference or interest", candidate.title);
    }

    @Test
    public void capturesLearningFocus() {
        AutoMemoryCaptureEngine.Candidate candidate =
                AutoMemoryCaptureEngine.extract("I am learning algebra to improve my problem solving skills.");
        assertNotNull(candidate);
        assertEquals("Learning", candidate.category);
    }

    @Test
    public void capturesCurrentProject() {
        AutoMemoryCaptureEngine.Candidate candidate =
                AutoMemoryCaptureEngine.extract("I am building OmniMind as an offline personal knowledge assistant.");
        assertNotNull(candidate);
        assertEquals("Projects", candidate.category);
    }

    @Test
    public void capturesExplicitGoal() {
        AutoMemoryCaptureEngine.Candidate candidate =
                AutoMemoryCaptureEngine.extract("My goal is to improve my mental math and problem solving skills.");
        assertNotNull(candidate);
        assertEquals("Learning", candidate.category);
    }

    @Test
    public void rejectsQuestionsGreetingsAndRandomStatements() {
        assertNull(AutoMemoryCaptureEngine.extract("What should I learn next?"));
        assertNull(AutoMemoryCaptureEngine.extract("Hello, how are you?"));
        assertNull(AutoMemoryCaptureEngine.extract("I think this is interesting."));
        assertNull(AutoMemoryCaptureEngine.extract("I am happy today."));
    }

    @Test
    public void rejectsTemporaryAndIncompleteStatements() {
        assertNull(AutoMemoryCaptureEngine.extract("I am working on this today."));
        assertNull(AutoMemoryCaptureEngine.extract("I like math."));
        assertNull(AutoMemoryCaptureEngine.extract("I am currently doing this right now."));
    }

    @Test
    public void rejectsSensitiveHealthAndPrivateInformation() {
        assertNull(AutoMemoryCaptureEngine.extract("I am trying to gain muscle and change my weight."));
        assertNull(AutoMemoryCaptureEngine.extract("I have anxiety and take medication every day."));
        assertNull(AutoMemoryCaptureEngine.extract("I live in Zamboanga City and study mathematics."));
        assertNull(AutoMemoryCaptureEngine.extract("I prefer using password 123456 for this account."));
        assertNull(AutoMemoryCaptureEngine.extract("I am interested in dating boys and girls."));
        assertNull(AutoMemoryCaptureEngine.extract("I prefer the conservative political party."));
        assertNull(AutoMemoryCaptureEngine.extract("I am proud of my ethnic background."));
        assertNull(AutoMemoryCaptureEngine.extract("I prefer studying the Bible every evening."));
        assertNull(AutoMemoryCaptureEngine.extract("I enjoy drinking beer with dinner."));
    }

    @Test
    public void normalizesPunctuationForDuplicateDetection() {
        assertEquals(
                AutoMemoryCaptureEngine.normalizeForComparison("I prefer step-by-step explanations."),
                AutoMemoryCaptureEngine.normalizeForComparison("I prefer step by step explanations"));
    }
}
