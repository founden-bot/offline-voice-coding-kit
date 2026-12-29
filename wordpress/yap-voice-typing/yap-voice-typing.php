<?php
/**
 * Plugin Name:       Yap Voice Typing: Dictation for Block Editor
 * Plugin URI:        https://yapapp.cc/download?utm_source=wordpress-plugin&utm_medium=store&utm_campaign=wordpress-dictation
 * Description:       Dictate directly into the WordPress Block Editor with browser speech recognition and export site vocabulary for 100% offline dictation with Yap.
 * Version:           1.0.0
 * Requires at least: 6.2
 * Requires PHP:      7.4
 * Author:            O-mega Enterprise, Inc. (Yap)
 * Author URI:        https://yapapp.cc
 * License:           GPLv2 or later
 * License URI:       https://www.gnu.org/licenses/gpl-2.0.html
 * Text Domain:       yap-voice-typing
 *
 * @package YapVoiceTyping
 */

if ( ! defined( 'ABSPATH' ) ) {
	exit;
}

define( 'YAPVT_VERSION', '1.0.0' );
define( 'YAPVT_PLUGIN_DIR', plugin_dir_path( __FILE__ ) );
define( 'YAPVT_PLUGIN_URL', plugin_dir_url( __FILE__ ) );

/**
 * Enqueue the Gutenberg Block Editor sidebar script and styles.
 *
 * @return void
 */
function yapvt_enqueue_block_editor_assets() {
	$script_path = YAPVT_PLUGIN_DIR . 'assets/editor-sidebar.js';
	$style_path  = YAPVT_PLUGIN_DIR . 'assets/editor-sidebar.css';

	wp_enqueue_script(
		'yapvt-editor-sidebar',
		YAPVT_PLUGIN_URL . 'assets/editor-sidebar.js',
		array(
			'wp-plugins',
			'wp-editor',
			'wp-element',
			'wp-components',
			'wp-data',
			'wp-blocks',
			'wp-i18n',
		),
		file_exists( $script_path ) ? (string) filemtime( $script_path ) : YAPVT_VERSION,
		true
	);

	wp_enqueue_style(
		'yapvt-editor-sidebar',
		YAPVT_PLUGIN_URL . 'assets/editor-sidebar.css',
		array(),
		file_exists( $style_path ) ? (string) filemtime( $style_path ) : YAPVT_VERSION
	);

	$site_terms = yapvt_collect_site_terms();

	wp_localize_script(
		'yapvt-editor-sidebar',
		'yapvtConfig',
		array(
			'version'     => YAPVT_VERSION,
			'locale'      => get_locale(),
			'downloadUrl' => 'https://yapapp.cc/download?utm_source=wordpress-plugin&utm_medium=store&utm_campaign=wordpress-dictation',
			'supportUrl'  => 'https://yapapp.cc/support',
			'siteTerms'   => $site_terms,
		)
	);
}
add_action( 'enqueue_block_editor_assets', 'yapvt_enqueue_block_editor_assets' );

/**
 * Collect public category and tag names so writers can export a Custom Words JSON
 * file for offline speech recognition accuracy in Yap Desktop.
 *
 * @return array<int, string>
 */
function yapvt_collect_site_terms() {
	$names = array();

	$categories = get_categories(
		array(
			'hide_empty' => false,
			'number'     => 50,
		)
	);
	if ( is_array( $categories ) ) {
		foreach ( $categories as $cat ) {
			if ( isset( $cat->name ) && is_string( $cat->name ) ) {
				$clean = trim( wp_strip_all_tags( $cat->name ) );
				if ( strlen( $clean ) >= 2 && strtolower( $clean ) !== 'uncategorized' ) {
					$names[] = $clean;
				}
			}
		}
	}

	$tags = get_tags(
		array(
			'hide_empty' => false,
			'number'     => 80,
		)
	);
	if ( is_array( $tags ) ) {
		foreach ( $tags as $tag ) {
			if ( isset( $tag->name ) && is_string( $tag->name ) ) {
				$clean = trim( wp_strip_all_tags( $tag->name ) );
				if ( strlen( $clean ) >= 2 ) {
					$names[] = $clean;
				}
			}
		}
	}

	return array_values( array_unique( $names ) );
}
