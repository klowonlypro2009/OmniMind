package com.omnimind.app;

import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertTrue;

import java.util.Arrays;
import java.util.Collections;

import org.junit.Test;

public class PersonalMemoryEngineTest {
    private MemoryDatabase.Memory memory(long id, String title, String content,
                                         String category, String tags, long createdAt) {
        MemoryDatabase.Memory value = new MemoryDatabase.Memory();
        value.id = id;
        value.title = title;
        value.content = content;
        value.category = category;
        value.tags = tags;
        value.createdAt = createdAt;
        value.updatedAt = createdAt;
        return value;
    }

    @Test
    public void profileUsesOnlyExplicitDurableFirstPersonFacts() {
        MemoryDatabase.Memory preference = memory(1, "Preference or interest",
                "I prefer step-by-step explanations when learning new topics.", "Personal", "", 10);
        MemoryDatabase.Memory goal = memory(2, "Goal or priority",
                "I want to improve my algebra problem solving skills every week.", "Learning", "", 20);
        MemoryDatabase.Memory timedEvent = memory(3, "Life update",
                "I rest at 12:30 PM on Dec 20, 2026.", "Personal", "", 30);
        MemoryDatabase.Memory junkTitle = memory(4, "hello",
                "I keep this greeting as a small note for later reference.", "Personal", "", 40);
        MemoryDatabase.Memory unrelated = memory(5, "Niga and Sjjsj",
                "A random note with no clear personal statement attached.", "Notes", "", 50);

        String packet = PersonalMemoryEngine.enrich("UNRELATED RETRIEVAL RESULTS",
                "What do you know about me?",
                Arrays.asList(preference, goal, timedEvent, junkTitle, unrelated),
                Collections.singletonList(unrelated), Collections.emptyList());

        assertTrue(packet.contains("I prefer step-by-step explanations"));
        assertTrue(packet.contains("I want to improve my algebra"));
        assertFalse(packet.contains("12:30 PM"));
        assertFalse(packet.contains("Niga and Sjjsj"));
        assertFalse(packet.contains("hello"));
        assertFalse(packet.contains("UNRELATED RETRIEVAL RESULTS"));
        assertFalse(packet.contains("Saved "));
    }

    @Test
    public void profileFallbackUsesSecondPerson() {
        MemoryDatabase.Memory preference = memory(1, "Preference or interest",
                "I prefer step-by-step explanations when learning new topics.", "Personal", "", 10);
        String answer = PersonalMemoryEngine.buildProfileFallback(Collections.singletonList(preference));
        assertTrue(answer.contains("your saved memories"));
        assertTrue(answer.contains("You prefer step-by-step explanations"));
        assertFalse(answer.contains("I prefer step-by-step explanations"));
    }

    @Test
    public void profileVoiceLeakIsDetected() {
        assertTrue(PersonalMemoryEngine.hasProfileVoiceLeak("I know I rest at 12:30 PM."));
        assertTrue(PersonalMemoryEngine.hasProfileVoiceLeak("I am learning this today."));
        assertFalse(PersonalMemoryEngine.hasProfileVoiceLeak("You prefer step-by-step explanations."));
    }

    @Test
    public void emptyProfileDoesNotReuseArbitraryRetrievalEvidence() {
        String packet = PersonalMemoryEngine.enrich("JUNK RESULT",
                "What do you know about me?", Collections.emptyList(),
                Collections.emptyList(), Collections.emptyList());
        assertTrue(packet.contains("NO RELIABLE PROFILE FACTS FOUND"));
        assertFalse(packet.contains("JUNK RESULT"));
    }

    @Test
    public void profileQuestionIntentIsRecognized() {
        assertTrue(PersonalMemoryEngine.isProfileQuestion("What do you know about me?"));
        assertTrue(PersonalMemoryEngine.shouldRecallPersonalContext("What are my goals?"));
        assertTrue(PersonalMemoryEngine.shouldRecallPersonalContext("What am I working on?"));
        assertFalse(PersonalMemoryEngine.shouldRecallPersonalContext("How does gravity work?"));
    }
}
