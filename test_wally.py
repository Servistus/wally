from wally import CONTEXT, MAX_REPLY, PERSONA, build_prompt


class Words:
    """One token per word."""
    def apply_chat_template(self, messages, add_generation_prompt):
        return " ".join(m["content"] for m in messages).split()


PERSONA_WORDS = len(Words().apply_chat_template(PERSONA, True))


def turn(role, n):
    return {"role": role, "content": f"{role} " * n}


def test_short_conversation_is_kept_whole():
    ids = build_prompt(Words(), [turn("user", 5), turn("assistant", 5), turn("user", 5)])
    assert len(ids) == PERSONA_WORDS + 15


def test_oldest_turns_are_dropped_first():
    ids = build_prompt(Words(), [turn("user", 900), turn("assistant", 900), turn("user", 100), turn("assistant", 100), turn("user", 7)])
    assert len(ids) <= CONTEXT - MAX_REPLY
    assert len(ids) == PERSONA_WORDS + 207


def test_message_too_long_on_its_own():
    assert build_prompt(Words(), [turn("user", 3000)]) is None
