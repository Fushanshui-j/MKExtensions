Pod::Spec.new do |s|
  s.name = 'MKFoundation'
  s.version = '1.0.0'
  s.summary = '基础类型扩展、文件、时间和版本管理'
  s.homepage = 'https://github.com/Fushanshui-j/MKFoundation'
  s.author = 'Fushanshui'
  s.license = { :type => 'Proprietary', :file => 'LICENSE' }
  s.source = { :git => 'https://github.com/Fushanshui-j/MKFoundation.git', :tag => s.version.to_s }
  s.ios.deployment_target = '16.0'
  s.swift_version = '6.0'
  s.source_files = 'Sources/MKFoundation/**/*.swift'
end
