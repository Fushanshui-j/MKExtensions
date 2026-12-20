Pod::Spec.new do |s|
  s.name = 'MKExtensions'
  s.version = '1.0.0'
  s.summary = 'Foundation、UIKit、SwiftUI 类型扩展与 .mk 工具'
  s.homepage = 'https://github.com/Fushanshui-j/MKExtensions'
  s.author = 'Fushanshui'
  s.license = { :type => 'Proprietary', :file => 'LICENSE' }
  s.source = { :git => 'https://github.com/Fushanshui-j/MKExtensions.git', :tag => s.version.to_s }
  s.ios.deployment_target = '16.0'
  s.swift_version = '6.0'
  s.source_files = 'MKExtensions/Classes/**/*'
end
