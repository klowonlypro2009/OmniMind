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
    public void profileQuestionBuildsAllFivePersonalMemoryLayers() {
        MemoryDatabase.Memory profile = memory(1, "About me",
                "I enjoy calisthenics and prefer step-by-step explanations.", "Personal", "interests", 10);
        MemoryDatabase.Memory goal = memory(2, "Goal",
                "I want to improve my algebra problem solving.", "Projects", "math", 20);
        MemoryDatabase.Memory event = memory(3, "School transition",
                "I started at a new school after changing my schedule last year.", "Notes", "school", 30);
        MemoryDatabase.Memory growth = memory(4, "Learning",
                "I practice mental math to improve speed.", "Learning", "math", 40);

        String packet = PersonalMemoryEngine.enrich("BASE EVIDENCE",
                "What do you know about me?",
                Arrays.asList(profile, goal, event, growth),
                Collections.singletonList(profile),
                Collections.emptyList());

        assertTrue(packet.contains("STABLE PROFILE"));
        assertTrue(packet.contains("GOALS AND PRIORITIES"));
        assertTrue(packet.contains("IMPORTANT EVENTS AND EXPERIENCES"));
        assertTrue(packet.contains("LEARNING AND DEVELOPMENT"));
        assertTrue(packet.contains("CONNECTED OR RELATED MEMORIES"));
        assertTrue(packet.contains("prefer step-by-step"));
    }

    @Test
    public void relatedMemoriesAreAddedAsPossibleConnections() {
        MemoryDatabase.Memory first = memory(1, "OmniMind Android app",
                "An offline personal assistant with local memory.", "Projects", "omnimind android offline", 10);
        MemoryDatabase.Memory related = memory(2, "Personal assistant development",
                "Building an offline app that connects personal knowledge.", "Projects", "omnimind offline", 20);

        String packet = PersonalMemoryEngine.enrich("BASE EVIDENCE", "What is my Android project?",
                Arrays.asList(first, related), Collections.singletonList(first), Collections.emptyList());

        assertTrue(packet.contains("RELATED MEMORIES"));
        assertTrue(packet.contains("Personal assistant development"));
    }

    @Test
    public void emptyMemoryStoreDoesNotChangeBasePrompt() {
        assertFalse(PersonalMemoryEngine.isProfileQuestion("How does gravity work?"));
        assertTrue(PersonalMemoryEngine.isProfileQuestion("Tell me about myself"));
        assertTrue(IntelligenceEngine.isMemoryQuestion("What do you know about me?"));
        assertTrue(IntelligenceEngine.isMemoryQuestion("What am I working on?"));
        assertTrue(PersonalMemoryEngine.shouldRecallPersonalContext("What am I working on?"));
        assertTrue(PersonalMemoryEngine.shouldRecallPersonalContext("What are my goals?"));
        assertTrue(PersonalMemoryEngine.enrich("BASE", "What do you know about me?",
                Collections.emptyList(), Collections.emptyList(), Collections.emptyList()).equals("BASE"));
    }
}
