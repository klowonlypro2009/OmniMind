package com.omnimind.app;

import java.util.Arrays;
import java.util.HashSet;
import java.util.Locale;
import java.util.Set;
import java.util.regex.Pattern;

/**
 * Conservative, fully offline extraction of durable first-person facts.
 * This first version deliberately prefers missed memories over false memories.
 */
public final class AutoMemoryCaptureEngine {
    public static final class Candidate {
        public final String title;
        public final String content;
        public final String category;
        public final String tags;

        Candidate(String title, String content, String category, String tags) {
            this.title = title;
            this.content = content;
            this.category = category;
            this.tags = tags;
        }
    }

    private static final Pattern FIRST_PERSON = Pattern.compile(
            "^(?:remember(?: that)?\\s+)?(?:i\\b|i'm\\b|i am\\b|my\\b).*",
            Pattern.CASE_INSENSITIVE);
    private static final Pattern WORD = Pattern.compile("[\\p{L}\\p{N}]+");
    private static final Set<String> SENSITIVE_TERMS = new HashSet<>(Arrays.asList(
            "health", "medical", "doctor", "diagnosis", "diagnosed", "medicine", "medication",
            "therapy", "therapist", "depression", "depressed", "anxiety", "anxious", "adhd",
            "autism", "disorder", "illness", "disease", "pain", "injury", "hospital",
            "weight", "skinny", "overweight", "muscle", "calorie", "diet", "blood", "symptom",
            "pregnant", "disability", "religion", "religious", "muslim", "christian", "catholic",
            "hindu", "buddhist", "jewish", "atheist", "politics", "political", "vote", "voting",
            "party", "sexual", "sexually", "orientation", "password", "passcode", "pin",
            "bank", "banking", "account", "credit", "debt", "salary", "income", "ssn",
            "address", "phone", "email", "location", "live in", "home address", "born",
            "birthday", "age", "minor", "crime", "criminal", "arrest", "arrested",
            "lawsuit", "gay", "lesbian", "bisexual", "transgender", "heterosexual",
            "homosexual", "sexuality", "dating", "girlfriend", "boyfriend",
            "race", "racial", "ethnicity", "ethnic", "indigenous", "immigration",
            "refugee", "election", "candidate", "campaign", "democrat", "republican",
            "socialist", "communist", "conservative", "liberal", "leftist", "right wing",
            "trade union", "union member", "bible", "quran", "koran", "torah",
            "church", "mosque", "temple", "prayer", "worship", "faith",
            "alcohol", "beer", "wine", "liquor", "smoking", "cigarette", "vape",
            "nicotine", "marijuana", "cannabis", "gambling", "addiction", "substance"
    ));

    private AutoMemoryCaptureEngine() { }

    public static Candidate extract(String raw) {
        if (raw == null) return null;
        String content = raw.trim().replaceAll("\\s+", " ");
        if (content.length() < 18 || content.length() > 240) return null;
        if (content.indexOf('?') >= 0 || content.indexOf('\n') >= 0) return null;
        if (!FIRST_PERSON.matcher(content).matches()) return null;

        String normalized = normalizeForComparison(content);
        if (normalized.isEmpty() || isSensitive(normalized) || isTemporary(normalized)) return null;
        if (wordCount(normalized) < 5) return null;

        String lower = content.toLowerCase(Locale.ROOT);
        boolean preference = startsWithAny(lower,
                "i prefer ", "i like ", "i enjoy ", "i dislike ", "i don't like ",
                "i do not like ", "i'm interested in ", "i am interested in ",
                "my favorite ", "my favourite ");
        boolean learning = startsWithAny(lower,
                "i am learning ", "i'm learning ", "i study ", "i am studying ",
                "i'm studying ", "i practice ", "i practise ", "i am practicing ",
                "i'm practicing ", "i am practising ", "i'm practising ",
                "i want to focus on ", "my learning goal ", "my study goal ",
                "my goal is to improve ", "my goal is to learn ", "my goal is to study ",
                "i want to improve ", "i want to learn ", "i want to study ",
                "i plan to learn ", "i plan to study ", "i plan to practice ");
        boolean project = startsWithAny(lower,
                "i am building ", "i'm building ", "i am developing ", "i'm developing ",
                "i am working on ", "i'm working on ", "i am creating ", "i'm creating ",
                "i plan to build ", "i plan to create ", "i plan to develop ",
                "my project is ", "my current project is ");
        boolean goal = startsWithAny(lower,
                "my goal is ", "my priority is ", "i aim to ", "i intend to ",
                "i plan to ", "i want to focus on ", "i want to improve ",
                "i want to learn ", "i want to study ");

        if (!(preference || learning || project || goal)) return null;

        String category;
        String title;
        if (project) {
            category = "Projects";
            title = "Current project";
        } else if (learning) {
            category = "Learning";
            title = "Learning focus";
        } else if (goal) {
            category = "Personal";
            title = "Goal or priority";
        } else {
            category = "Personal";
            title = "Preference or interest";
        }

        return new Candidate(title, content, category, "auto-captured");
    }

    public static String normalizeForComparison(String value) {
        if (value == null) return "";
        return value.toLowerCase(Locale.ROOT)
                .replaceAll("[^\\p{L}\\p{N}]+", " ")
                .replaceAll("\\s+", " ")
                .trim();
    }

    private static boolean isSensitive(String value) {
        for (String term : SENSITIVE_TERMS) {
            if (value.matches(".*\\b" + Pattern.quote(term) + "\\b.*")) return true;
        }
        return value.matches(".*\\b\\d{2,}\\b.*") ||
                value.contains("@") || value.contains("://");
    }

    private static boolean isTemporary(String value) {
        return containsAny(value,
                "today", "yesterday", "tomorrow", "tonight", "this morning",
                "this afternoon", "this evening", "right now", "for now",
                "just happened", "at the moment");
    }

    private static boolean startsWithAny(String value, String... prefixes) {
        for (String prefix : prefixes) if (value.startsWith(prefix)) return true;
        return false;
    }

    private static boolean containsAny(String value, String... terms) {
        for (String term : terms) if (value.contains(term)) return true;
        return false;
    }

    private static int wordCount(String value) {
        java.util.regex.Matcher matcher = WORD.matcher(value);
        int count = 0;
        while (matcher.find()) count++;
        return count;
    }
}
