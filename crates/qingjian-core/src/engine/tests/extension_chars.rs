//! 扩展区生僻字的过滤与例外。

use qingjian_dictionary::Dictionary;

use super::texts_of;
use crate::{CustomPhrase, Engine};

#[test]
fn extension_chars_are_hidden_until_enabled() {
    let mut engine = Engine::new(Dictionary::parse("都\tdou\t9000\n𠰒\tdou\t0\n").unwrap());
    engine.set_input("dou");
    let texts = texts_of(&engine);
    assert!(texts.iter().any(|text| text == "都"));
    assert!(!texts.iter().any(|text| text == "𠰒"));

    engine.set_extension_chars(true);
    assert!(texts_of(&engine).iter().any(|text| text == "𠰒"));
}

#[test]
fn rare_syllables_keep_their_extension_chars() {
    let mut engine = Engine::new(Dictionary::parse("𰻝\tbiang\t0\n").unwrap());
    engine.set_input("biang");
    assert!(texts_of(&engine).iter().any(|text| text == "𰻝"));
}

#[test]
fn extension_chars_in_custom_phrases_are_kept() {
    let mut engine = Engine::new(Dictionary::parse("都\tdou\t9000\n").unwrap());
    engine
        .set_custom_phrases(vec![CustomPhrase::new("dou", "𠰒")])
        .unwrap();
    engine.set_input("dou");
    assert!(texts_of(&engine).iter().any(|text| text == "𠰒"));
}
