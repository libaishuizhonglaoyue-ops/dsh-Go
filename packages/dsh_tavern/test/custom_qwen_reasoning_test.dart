// [logic-opt] Regression tests for custom OpenAI-compatible Qwen3/QwQ thinking
// control. Verifies the additive patch in lib/src/prompt/reasoning.dart and that
// existing OpenAI/azure/openrouter/kobold projections are unchanged.
// Run: dart test test/custom_qwen_reasoning_test.dart  (pure Dart, no Flutter).
import 'package:dsh_tavern/dsh_tavern.dart';
import 'package:test/test.dart';

void main() {
  Map<String, Object?> body(String source, String model, Object? effort, {bool show = true}) =>
      const PromptAssembler()
          .assemble(
            PromptInput(
              preset: ChatPreset({
                'reasoning_effort': effort,
                'show_thoughts': show,
                'chat_completion_source': 'deepseek',
              }),
              card: const {},
              history: const [],
              model: model,
              deepseek: false,
              chatCompletionSource: source,
            ),
          )
          .body;

  test('custom Qwen3 relay: 不思考/min/none/off disables thinking', () {
    expect(body('custom', 'Huihui-Qwen3.8-27B-abliterated', 'min')['chat_template_kwargs'],
        {'enable_thinking': false});
    expect(body('custom', 'qwen3-27b', 'none')['chat_template_kwargs'], {'enable_thinking': false});
    expect(body('custom', 'QwQ-32B', 'off')['chat_template_kwargs'], {'enable_thinking': false});
  });

  test('custom Qwen3 relay: higher tiers enable thinking', () {
    expect(body('custom', 'qwen3-27b', 'low')['chat_template_kwargs'], {'enable_thinking': true});
    expect(body('custom', 'qwen3-27b', 'high')['chat_template_kwargs'], {'enable_thinking': true});
    expect(body('custom', 'qwen3-27b', 'max')['chat_template_kwargs'], {'enable_thinking': true});
  });

  test('auto/null leaves model default untouched for custom Qwen3', () {
    expect(body('custom', 'qwen3-27b', 'auto').containsKey('chat_template_kwargs'), isFalse);
    expect(body('custom', 'qwen3-27b', null).containsKey('chat_template_kwargs'), isFalse);
  });

  test('non-Qwen custom models and other sources are unchanged', () {
    expect(body('custom', 'some-llama-70b', 'min').containsKey('chat_template_kwargs'), isFalse);
    expect(body('custom', 'koboldcpp/local', 'max')['reasoning_effort'], 'xhigh');
    expect(body('openai', 'gpt-5', 'min')['reasoning_effort'], 'minimal');
    expect(body('openai', 'gpt-5.4', 'min')['reasoning_effort'], 'none');
    expect(body('openrouter', 'model', 'min', show: false)['reasoning'], {'exclude': true, 'effort': 'none'});
  });
}