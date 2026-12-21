import * as React from 'react';
import {requireNativeComponent, StyleProp, StyleSheet, ViewStyle} from 'react-native';

export interface HtmlViewProps {
  /** HTML document or fragment to render. */
  html: string;
  /** Text zoom percentage (Android only, default 100). */
  textZoom?: number;
  style?: StyleProp<ViewStyle>;
}

const NativeHtmlView = requireNativeComponent<HtmlViewProps>('AEPHtmlView');

/**
 * Renders an HTML string in a native web view with JavaScript disabled and
 * navigation blocked, so offer content is display-only.
 */
export function HtmlView({html, textZoom = 100, style}: HtmlViewProps) {
  return <NativeHtmlView html={html} textZoom={textZoom} style={style ?? styles.fill} />;
}

const styles = StyleSheet.create({fill: {flex: 1}});

export default HtmlView;
