/* voice.js - Text-to-speech advisory player for local/illiterate farmers */

let speechUtterance = null;
let isSpeaking = false;
let currentVoiceScript = "";

function setVoiceScript(text) {
    currentVoiceScript = text;
    const playBtn = document.getElementById("voicePlayBtn");
    if (playBtn) {
        if (text && text.trim().length > 0) {
            playBtn.removeAttribute("disabled");
        } else {
            playBtn.setAttribute("disabled", "true");
        }
    }
}

function playCurrentVoiceAdvisory() {
    const playBtn = document.getElementById("voicePlayBtn");
    if (!currentVoiceScript || currentVoiceScript.trim().length === 0) {
        alert("No voice advisory available to play.");
        return;
    }

    if (isSpeaking) {
        // Stop speaking
        window.speechSynthesis.cancel();
        isSpeaking = false;
        if (playBtn) {
            playBtn.innerHTML = `
                <span class="material-symbols-outlined text-2xl">volume_up</span>
                <span>📢 PLAY LOCAL VOICE ADVISORY</span>
            `;
            playBtn.style.background = "#1e1b4b";
        }
    } else {
        // Start speaking
        window.speechSynthesis.cancel(); // Cancel any ongoing speech
        speechUtterance = new SpeechSynthesisUtterance(currentVoiceScript);
        
        // Try to pick a native/Hindi/regional sounding voice if available
        const voices = window.speechSynthesis.getVoices();
        const regionalVoice = voices.find(v => v.lang.startsWith("hi") || v.lang.includes("IN")) || voices[0];
        if (regionalVoice) {
            speechUtterance.voice = regionalVoice;
        }

        speechUtterance.rate = 0.9; // Speak slightly slower for clarity
        speechUtterance.pitch = 1.0;

        speechUtterance.onend = function () {
            isSpeaking = false;
            if (playBtn) {
                playBtn.innerHTML = `
                    <span class="material-symbols-outlined text-2xl">volume_up</span>
                    <span>📢 PLAY LOCAL VOICE ADVISORY</span>
                `;
                playBtn.style.background = "#1e1b4b";
            }
        };

        speechUtterance.onerror = function () {
            isSpeaking = false;
            if (playBtn) {
                playBtn.innerHTML = `
                    <span class="material-symbols-outlined text-2xl">volume_up</span>
                    <span>📢 PLAY LOCAL VOICE ADVISORY</span>
                `;
                playBtn.style.background = "#1e1b4b";
            }
        };

        isSpeaking = true;
        if (playBtn) {
            playBtn.innerHTML = `
                <span class="material-symbols-outlined text-2xl">stop</span>
                <span>⏹️ STOP VOICE ADVISORY</span>
            `;
            playBtn.style.background = "#dc2626"; // red stop button
        }
        window.speechSynthesis.speak(speechUtterance);
    }
}

// Pre-load voices on load
if (typeof window !== 'undefined' && 'speechSynthesis' in window) {
    window.speechSynthesis.onvoiceschanged = () => {
        window.speechSynthesis.getVoices();
    };
}
