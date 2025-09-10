use std::env;
use std::io;
use std::process;
use std::collections::HashSet;

fn match_pattern(input_line: &str, pattern: &str) -> bool {
    match pattern {
        "\\w" if alpha_numeric_found(input_line) => true,
        "\\d" if digit_found(input_line) => true,
        _ if input_line.contains(pattern) => true,
        _ if char_group_found(input_line, pattern) => true,
        _ => false
    }
}

fn digit_found(input_line: &str) -> bool {
    for c in input_line.chars() {
        if c.is_ascii_digit() {
            return true;
        }
    }
    false
}

fn alpha_numeric_found(input_line: &str) -> bool {
    for c in input_line.chars() {
        if c.is_alphanumeric()  || c == '_' {
            return true;
        }
    }
    false
}

enum CharGroup {
    Zero,
    Open,
    Close,
}


fn get_character_group(input_line: &str) -> (bool, HashSet<char>) {
    let mut is_negative = false;
    let mut char_set: HashSet<char> = HashSet::new();
    let mut tracker = CharGroup::Zero;
    let mut chars = input_line.chars().peekable();
    while let Some(current) = chars.next() {
        if let Some(&next) = chars.peek() {
        match (&tracker, current, next) {
            (CharGroup::Zero, '[', '^') => {
                tracker = CharGroup::Open;
                is_negative = true;
            },
            (CharGroup::Zero, '[', _) => {
                tracker = CharGroup::Open;
                char_set.insert(next);
            },
            (CharGroup::Open, _, ']') => tracker = CharGroup::Close,
            (CharGroup::Open, _, _) => {
                char_set.insert(next);
            },
            (CharGroup::Close, _, _) => break,
            _ => {}
        }
        }
    }
    ( is_negative, char_set )
    }

fn char_group_found(input_line: &str, pattern: &str) -> bool {
    let (is_negative, char_set) = get_character_group(pattern);
    input_line.chars().any(|c| is_negative ^ char_set.contains(&c))
}


// Usage: echo <input_text> | your_program.sh -E <pattern>
fn main() {
    // You can use print statements as follows for debugging, they'll be visible when running tests.
    eprintln!("Logs from your program will appear here!");

    if env::args().nth(1).unwrap() != "-E" {
        println!("Expected first argument to be '-E'");
        process::exit(1);
    }

    let pattern = env::args().nth(2).unwrap();
    let mut input_line = String::new();

    io::stdin().read_line(&mut input_line).unwrap();

    if match_pattern(&input_line, &pattern) {
        eprintln!("exit 0");
        process::exit(0)
    } else {
        eprintln!("exit 1");
        process::exit(1)
    }
}
