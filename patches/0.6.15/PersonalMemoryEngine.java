package com.omnimind.app;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** Builds a structured, on-device view of existing memories without changing SQLite. */
public final class PersonalMemoryEngine {
    private static final Pattern WORDS = Pattern.compile("[\\p{L}\\p{N}]{3,}");
    private static final int EXTRA_LIMIT = 1900;
    private static final int ITEM_LIMIT = 140;
    private static final Pattern PROFILE_TEMPORAL = Pattern.compile(
            "(?i)\\b(today|yesterday|tomorrow|tonight|right now|at the moment|this morning|this afternoon|this evening)\\b|" +
            "\\b\\d{1,2}(?::\\d{2})?\\s*(?:am|pm)\\b|" +
            "\\b(?:jan(?:uary)?|feb(?:ruary)?|mar(?:ch)?|apr(?:il)?|may|jun(?:e)?|jul(?:y)?|aug(?:ust)?|sep(?:tember)?|oct(?:ober)?|nov(?:ember)?|dec(?:ember)?)\\s+\\d{1,2}(?:,?\\s+20\\d{2})?\\b|" +
            "\\b20\\d{2}\\b");
    private static final Set<String> STOP = new HashSet<>(Arrays.asList(
            "about", "after", "again", "also", "and", "are", "because", "been", "before",
            "but", "can", "did", "does", "for", "from", "have", "how", "into", "its",
            "just", "like", "many", "more", "most", "not", "one", "our", "out", "over",
            "saved", "save", "that", "the", "their", "them", "there", "these", "they",
            "this", "those", "through", "what", "when", "where", "which", "while", "who",
            "with", "would", "your", "you", "memory", "memories", "notes", "note", "thought",
            "thoughts", "tell", "show", "find", "know", "into", "than", "from"));
    private static final String[][] RELATED_GROUPS = {
            {"goal", "goals", "ambition", "ambitions", "aim", "target", "plan", "plans", "priority", "priorities"},
            {"study", "studying", "learning", "learn", "practice", "education", "school", "skill", "skills"},
            {"fitness", "exercise", "calisthenics", "workout", "training", "strength", "muscle"},
            {"project", "projects", "app", "application", "software", "coding", "programming", "development"},
            {"math", "mathematics", "algebra", "arithmetic", "calculation", "problem", "solving"}
    };

    private PersonalMemoryEngine() { }

    public static boolean isProfileQuestion(String question) {
        String q = norm(question);
        return q.contains("what do you know about me") || q.contains("tell me about myself") ||
                q.contains("describe me") || q.contains("my profile") || q.contains("my personality") ||
                q.contains("my interests") || q.contains("my strengths") || q.contains("what am i like") ||
                q.contains("who am i") || q.contains("what am i working on") ||
                q.contains("what am i learning") || q.contains("how am i progressing") ||
                q.contains("what have i improved");
    }

    public static String enrich(String basePacket, String question,
                                List<MemoryDatabase.Memory> allMemories,
                                List<MemoryDatabase.Memory> retrieved,
                                List<MemoryDatabase.Memory> connected) {
        String base = basePacket == null ? "" : basePacket.trim();
        List<MemoryDatabase.Memory> all = allMemories == null ? Collections.emptyList() : allMemories;
        if (all.isEmpty()) {
            return isProfileQuestion(question) ? buildProfileContext(all) : base;
        }

        boolean profileIntent = isProfileQuestion(question);
        if (profileIntent) return buildProfileContext(all);
        boolean goalIntent = hasAny(question, "goal", "ambition", "priority", "plan", "future", "aim");
        boolean growthIntent = hasAny(question, "progress", "improve", "improved", "growth", "skill", "learn", "study", "practice");
        boolean timelineIntent = hasAny(question, "history", "timeline", "happened", "experience", "event", "milestone");

        List<MemoryDatabase.Memory> profile = new ArrayList<>();
        List<MemoryDatabase.Memory> goals = new ArrayList<>();
        List<MemoryDatabase.Memory> episodes = new ArrayList<>();
        List<MemoryDatabase.Memory> growth = new ArrayList<>();
        for (MemoryDatabase.Memory m : all) {
            if (m == null) continue;
            Layer layer = classify(m);
            if (layer == Layer.PROFILE) profile.add(m);
            else if (layer == Layer.GOALS) goals.add(m);
            else if (layer == Layer.GROWTH) growth.add(m);
            else episodes.add(m);
        }
        Comparator<MemoryDatabase.Memory> newest = (a, b) -> Long.compare(timestamp(b), timestamp(a));
        profile.sort(newest);
        goals.sort(newest);
        episodes.sort(newest);
        growth.sort(newest);

        LinkedHashMap<Long, MemoryDatabase.Memory> links = new LinkedHashMap<>();
        if (connected != null) for (MemoryDatabase.Memory m : connected) if (m != null) links.put(m.id, m);
        List<MemoryDatabase.Memory> seeds = retrieved == null ? Collections.emptyList() : retrieved;
        Set<Long> seedIds = new HashSet<>();
        for (MemoryDatabase.Memory seed : seeds) if (seed != null) seedIds.add(seed.id);
        List<Scored> related = new ArrayList<>();
        for (MemoryDatabase.Memory candidate : all) {
            if (candidate == null || seedIds.contains(candidate.id) || links.containsKey(candidate.id)) continue;
            double best = 0;
            for (MemoryDatabase.Memory seed : seeds) if (seed != null) best = Math.max(best, similarity(seed, candidate));
            if (best >= 0.10) related.add(new Scored(candidate, best));
        }
        related.sort((a, b) -> Double.compare(b.score, a.score));
        for (int i = 0; i < Math.min(4, related.size()); i++) {
            MemoryDatabase.Memory m = related.get(i).memory;
            links.put(m.id, m);
        }

        StringBuilder extra = new StringBuilder();
        extra.append("\n\nPERSONAL MEMORY MAP")
                .append("\nDerived from saved entries on this device. It is not a separate source of facts.")
                .append("\nConnect details only when the saved evidence supports the relationship.\n");
        if (profileIntent) {
            layer(extra, "STABLE PROFILE — preferences, interests, background", profile, 2);
            layer(extra, "GOALS AND PRIORITIES", goals, 1);
            layer(extra, "IMPORTANT EVENTS AND EXPERIENCES", episodes, 1);
            layer(extra, "LEARNING AND DEVELOPMENT", growth, 1);
            if (links.isEmpty()) {
                extra.append("\nCONNECTED OR RELATED MEMORIES:\n  - No explicit or strong suggested memory links were found.\n");
            } else {
                layer(extra, "CONNECTED OR RELATED MEMORIES", new ArrayList<>(links.values()), 2);
            }
            extra.append("\nPROFILE RULE: Do not treat a recent sample as the user's complete identity.");
        } else if (goalIntent) {
            layer(extra, "GOALS AND PRIORITIES", goals, 2);
            layer(extra, "RELEVANT PERSONAL CONTEXT", profile, 1);
            layer(extra, "LEARNING AND DEVELOPMENT", growth, 1);
            layer(extra, "RELATED EXPERIENCES AND CONNECTIONS", new ArrayList<>(links.values()), 2);
        } else if (growthIntent) {
            layer(extra, "LEARNING AND DEVELOPMENT", growth, 2);
            layer(extra, "RELATED GOALS", goals, 1);
            layer(extra, "RELEVANT PERSONAL CONTEXT", profile, 1);
            layer(extra, "RELATED MEMORIES", new ArrayList<>(links.values()), 2);
        } else if (timelineIntent) {
            layer(extra, "IMPORTANT EVENTS AND EXPERIENCES", episodes, 2);
            layer(extra, "RELATED GOALS AND DEVELOPMENT", goals, 1);
            layer(extra, "RELATED MEMORIES", new ArrayList<>(links.values()), 2);
        } else {
            layer(extra, "RELATED MEMORIES — possible connections to retrieved evidence", new ArrayList<>(links.values()), 2);
            if (isPersonalQuestion(question)) {
                layer(extra, "RELEVANT PERSONAL CONTEXT", profile, 1);
                layer(extra, "RELEVANT GOALS", goals, 1);
                layer(extra, "RELEVANT LEARNING AND DEVELOPMENT", growth, 1);
            }
        }
        if (extra.length() > EXTRA_LIMIT) extra.setLength(EXTRA_LIMIT);
        return extra.length() > 0 ? base + extra : base;
    }

    /**
     * Determines whether the question needs the user's cross-memory context even
     * when ordinary keyword retrieval finds no exact lexical match.
     */
    public static boolean shouldRecallPersonalContext(String question) {
        if (isProfileQuestion(question)) return true;
        if (!isPersonalQuestion(question)) return false;
        return hasAny(question, "goal", "goals", "ambition", "ambitions", "priority",
                "priorities", "plan", "plans", "working on", "progress", "improve",
                "improved", "learning", "learned", "studying", "development",
                "history", "timeline", "experience", "experiences", "future");
    }

    /**
     * Builds a strict profile-only evidence packet. Profile questions must not
     * consume arbitrary recent notes, one-off activity logs, connected guesses,
     * or database timestamps as if those described stable personal traits.
     */
    private static String buildProfileContext(List<MemoryDatabase.Memory> memories) {
        List<MemoryDatabase.Memory> facts = new ArrayList<>();
        for (MemoryDatabase.Memory memory : memories) {
            if (isStrongProfileFact(memory)) facts.add(memory);
        }
        facts.sort((a, b) -> Long.compare(timestamp(b), timestamp(a)));

        StringBuilder out = new StringBuilder();
        out.append("PERSONAL PROFILE EVIDENCE ABOUT THE USER\n")
                .append("The following entries are explicit, durable first-person statements saved by the user.\n")
                .append("They describe the USER, not the assistant. Address the user as you/your.\n")
                .append("Do not speak as if you are the user. Do not infer a habit from a one-time event.\n")
                .append("No save dates or times are evidence about the user's routine.\n");
        if (facts.isEmpty()) {
            out.append("NO RELIABLE PROFILE FACTS FOUND.\n")
                    .append("Say that there are not enough clear personal details saved yet. ")
                    .append("Do not use unrelated note titles or invent a profile.");
            return out.toString();
        }

        int added = 0;
        for (MemoryDatabase.Memory memory : facts) {
            out.append("- ").append(safe(memory.title))
                    .append(" (").append(safe(memory.category)).append("): ")
                    .append(trim(safe(memory.content), 220)).append("\n");
            if (++added >= 8) break;
        }
        out.append("Answer the user's question using only these facts. ")
                .append("Do not turn a dated activity into a repeated routine.");
        return out.toString();
    }

    /** Deterministic, correctly voiced fallback for a profile answer the model mangles. */
    public static String buildProfileFallback(List<MemoryDatabase.Memory> memories) {
        List<MemoryDatabase.Memory> facts = new ArrayList<>();
        if (memories != null) {
            for (MemoryDatabase.Memory memory : memories) {
                if (isStrongProfileFact(memory)) facts.add(memory);
            }
        }
        facts.sort((a, b) -> Long.compare(timestamp(b), timestamp(a)));
        if (facts.isEmpty()) {
            return "I don't have enough clear, durable personal details saved to describe you accurately yet. " +
                    "The available entries do not contain reliable statements about your preferences, goals, or projects.";
        }
        StringBuilder out = new StringBuilder("From your saved memories, I can confidently say:\n");
        int added = 0;
        for (MemoryDatabase.Memory memory : facts) {
            out.append("• ").append(toSecondPerson(memory.content)).append("\n");
            if (++added >= 6) break;
        }
        return out.toString().trim();
    }

    private static String toSecondPerson(String source) {
        String value = safe(source);
        String lower = value.toLowerCase(Locale.ROOT);
        String[][] replacements = {
                {"i am ", "you are "}, {"i'm ", "you are "},
                {"i have ", "you have "}, {"i prefer ", "you prefer "},
                {"i like ", "you like "}, {"i enjoy ", "you enjoy "},
                {"i dislike ", "you dislike "}, {"i want to ", "you want to "},
                {"i want ", "you want "}, {"i plan to ", "you plan to "},
                {"i plan ", "you plan "}, {"i study ", "you study "},
                {"i am studying ", "you are studying "}, {"i'm studying ", "you are studying "},
                {"i am learning ", "you are learning "}, {"i'm learning ", "you are learning "},
                {"i practice ", "you practice "}, {"i practise ", "you practise "},
                {"my goal ", "your goal "}, {"my priority ", "your priority "},
                {"my preference ", "your preference "}, {"my project ", "your project "},
                {"my favorite ", "your favorite "}, {"my favourite ", "your favourite "}
        };
        for (String[] pair : replacements) {
            if (lower.startsWith(pair[0])) {
                return Character.toUpperCase(pair[1].charAt(0)) +
                        pair[1].substring(1) + value.substring(pair[0].length());
            }
        }
        if (lower.startsWith("my ")) return "Your " + value.substring(3);
        return "Your saved note says: " + value;
    }

    /** Detects the common first-person reversal where the model speaks as the user. */
    public static boolean hasProfileVoiceLeak(String answer) {
        String value = norm(answer);
        return value.contains("i know i ") ||
                value.matches(".*\\bi (?:am|like|prefer|want to|work on|study|learn|practice|rest|enjoy)\\b.*");
    }

    private static boolean isStrongProfileFact(MemoryDatabase.Memory memory) {
        if (memory == null) return false;
        String title = norm(memory.title);
        String content = norm(memory.content);
        if (title.isEmpty() || content.length() < 28 || countWords(content) < 6) return false;
        if (countWords(title) < 2 || hasAny(title, "hello", "hello world", "hrllo", "life", "untitled", "random", "test")) {
            return false;
        }
        if (PROFILE_TEMPORAL.matcher(content).find()) return false;
        return content.matches("^(?:i\\b|i'm\\b|i am\\b|my\\b|we\\b|our\\b).*");
    }

    private static int countWords(String value) {
        Matcher matcher = WORDS.matcher(value == null ? "" : value);
        int count = 0;
        while (matcher.find()) count++;
        return count;
    }

    private static Layer classify(MemoryDatabase.Memory m) {
        String text = norm(safe(m.title) + " " + safe(m.content) + " " + safe(m.tags) + " " + safe(m.category));
        if ("personal".equals(norm(m.category)) ||
                hasAny(text, "preference", "prefer", "interest", "like", "dislike", "strength",
                        "background", "about me", "personality", "value", "routine")) return Layer.PROFILE;
        if (hasAny(text, "goal", "ambition", "aim", "target", "plan", "priority", "dream",
                "objective", "want to", "intend", "future")) return Layer.GOALS;
        if ("learning".equals(norm(m.category)) ||
                hasAny(text, "learn", "study", "studying", "practice", "skill", "progress",
                        "improve", "improved", "development", "reflection", "lesson", "training")) return Layer.GROWTH;
        return Layer.EPISODE;
    }

    private static void layer(StringBuilder out, String heading, List<MemoryDatabase.Memory> items, int limit) {
        if (items == null || items.isEmpty()) return;
        out.append("\n").append(heading).append(":\n");
        int count = 0;
        for (MemoryDatabase.Memory m : items) {
            if (m == null) continue;
            out.append("  - [Memory ").append(m.id).append("] ").append(safe(m.title))
                    .append(" | ").append(safe(m.category))
                    .append("\n    ").append(trim(safe(m.content), ITEM_LIMIT)).append("\n");
            if (++count >= limit || out.length() >= EXTRA_LIMIT) break;
        }
    }

    private static double similarity(MemoryDatabase.Memory a, MemoryDatabase.Memory b) {
        Set<String> x = tokens(safe(a.title) + " " + safe(a.tags) + " " + safe(a.content));
        Set<String> y = tokens(safe(b.title) + " " + safe(b.tags) + " " + safe(b.content));
        if (x.isEmpty() || y.isEmpty()) return 0;
        int overlap = 0;
        for (String word : x) if (y.contains(word)) overlap++;
        double jaccard = (double) overlap / Math.max(1, x.size() + y.size() - overlap);
        Set<String> xt = tokens(safe(a.tags));
        Set<String> yt = tokens(safe(b.tags));
        int tagOverlap = 0;
        for (String tag : xt) if (yt.contains(tag)) tagOverlap++;
        return jaccard + Math.min(0.24, tagOverlap * 0.12) +
                (norm(a.category).equals(norm(b.category)) ? 0.035 : 0) +
                (sharesGroup(x, y) ? 0.14 : 0);
    }

    private static boolean sharesGroup(Set<String> a, Set<String> b) {
        for (String[] group : RELATED_GROUPS) {
            boolean foundA = false, foundB = false;
            for (String word : group) {
                if (a.contains(word)) foundA = true;
                if (b.contains(word)) foundB = true;
            }
            if (foundA && foundB) return true;
        }
        return false;
    }

    private static Set<String> tokens(String value) {
        Set<String> result = new LinkedHashSet<>();
        Matcher matcher = WORDS.matcher(norm(value));
        while (matcher.find()) if (!STOP.contains(matcher.group())) result.add(matcher.group());
        return result;
    }

    private static boolean isPersonalQuestion(String question) {
        return norm(question).matches(".*\\b(my|mine|me|myself|i|we|our)\\b.*");
    }

    private static boolean hasAny(String value, String... words) {
        String q = norm(value);
        for (String word : words) if (q.contains(norm(word))) return true;
        return false;
    }

    private static long timestamp(MemoryDatabase.Memory m) {
        return m.createdAt > 0 ? m.createdAt : m.updatedAt;
    }

    private static String safe(String s) { return s == null ? "" : s.trim(); }
    private static String trim(String s, int max) {
        return s.length() <= max ? s : s.substring(0, Math.max(0, max - 1)).trim() + "…";
    }
    private static String norm(String s) {
        return s == null ? "" : s.toLowerCase(Locale.ROOT).replaceAll("\\s+", " ").trim();
    }

    private enum Layer { PROFILE, GOALS, EPISODE, GROWTH }
    private static final class Scored {
        final MemoryDatabase.Memory memory;
        final double score;
        Scored(MemoryDatabase.Memory memory, double score) { this.memory = memory; this.score = score; }
    }
}
