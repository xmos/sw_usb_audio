// This file relates to internal XMOS infrastructure and should be ignored by external users

@Library('xmos_jenkins_shared_library@v0.56.0') _

// Get XCommon CMake.
// This is required for compiling a factory image for a DFU test using tools 15.2.1
// to test DFU across XTC tools versions.
def get_xcommon_cmake() {
  dir("${WORKSPACE}") {
    sh "git clone -b v1.3.0 git@github.com:xmos/xcommon_cmake"
  }
}

def build_dfu_test_config() {
  dir("app_usb_aud_xk_316_mc") {
    get_xcommon_cmake()
    sh "cmake -G 'Unix Makefiles' -B build_old_tools -DPARTIAL_TESTED_CONFIGS=1"
    sh "xmake -C build_old_tools -j16 1SMi2o2xxxxxx"
    // Create binary file using the old tools xflash that can be written into the device using xflash --write-all during the test
    sh "xflash bin/1SMi2o2xxxxxx/app_usb_aud_xk_316_mc_1SMi2o2xxxxxx.xe -o bin/1SMi2o2xxxxxx/app_usb_aud_xk_316_mc_1SMi2o2xxxxxx.bin"
    // Move to a different directory so it doesn't get overwritten when the same config is compiled with the latest tools
    sh 'mv bin/1SMi2o2xxxxxx bin/1SMi2o2xxxxxx_old_tools'
    sh 'for config in bin/1SMi2o2xxxxxx_old_tools/*.bin; do mv "$config" "${config/%.bin/_old_tools.bin}"; done'
    sh 'for config in bin/1SMi2o2xxxxxx_old_tools/*.xe; do mv "$config" "${config/%.xe/_old_tools.xe}"; done'
    sh 'rm -rf build_old_tools'
  }
}

// Host tools (xmos_mixer from lib_xua, xmosdfu from lib_dfu) are built from the dependency
// sources fetched by XCommon CMake during the Build stage. This keeps the tools at the same
// versions as the firmware under test, rather than copying artifacts from other Jenkins jobs.
//
// The workspace is the sandbox (top-level folder holding only the git repos), so the partial
// lib_xua/lib_dfu sources are unstashed and built in the workspace's tmp folder (outside the
// sandbox). Only the built executables are copied into their final locations, and the
// temporary build folder is removed afterwards.
def build_host_tool(String stashName, String srcSubdir, Closure buildAndCopy) {
  def buildRoot = "${pwd(tmp: true)}/host_tools_${stashName}"
  dir(buildRoot) {
    deleteDir()
    unstash stashName
    dir(srcSubdir) {
      buildAndCopy()
    }
    deleteDir()
  }
}

// Build the lib_xua mixer control app and copy it into destDir
def build_xmos_mixer(String destDir) {
  def dest = destDir.replace('\\', '/')
  build_host_tool('xmos_mixer_src', 'lib_xua/host_usb_mixer_control') {
    if (isUnix()) {
      sh 'make -f Makefile.OSX'
      sh "mkdir -p '${dest}' && cp xmos_mixer '${dest}/xmos_mixer'"
    } else {
      withVS() {
        bat 'msbuild host_usb_mixer_control.vcxproj /property:Configuration=Release /property:Platform=x64'
      }
      sh "mkdir -p '${dest}' && cp bin/Release/x64/host_usb_mixer_control.exe '${dest}/xmos_mixer.exe'"
    }
  }
}

// Build the lib_dfu xmosdfu host app and copy it into destDir (macOS only)
def build_xmosdfu(String destDir) {
  def dest = destDir.replace('\\', '/')
  build_host_tool('xmosdfu_src', 'lib_dfu/host/xmosdfu') {
    sh 'cmake -B build'
    sh 'cmake --build build'
    sh "mkdir -p '${dest}' && cp bin/xmosdfu '${dest}/xmosdfu'"
  }
}

getApproval()

pipeline {
  agent none

  parameters {
    string(
      name: 'TOOLS_VERSION',
      defaultValue: '15.3.1',
      description: 'The XTC tools version'
    )
    string(
      name: 'XMOSDOC_VERSION',
      defaultValue: 'v8.1.2',
      description: 'The xmosdoc version')

    string(
      name: 'INFR_APPS_VERSION',
      defaultValue: 'v3.6.0',
      description: 'The infr_apps version'
    )
    choice(name: 'TEST_LEVEL', choices: ['smoke', 'nightly', 'weekend'],
            description: 'The level of test coverage to run')
    string(
      name: 'PREV_TOOLS_VERSION',
      defaultValue: '15.2.1',
      description: 'The XTC tools version'
    )
  }
  options {
    skipDefaultCheckout()
    timestamps()
    buildDiscarder(xmosDiscardBuildSettings(onlyArtifacts=true))
  }
  stages {
    stage('Setup') {
      agent {
        label 'linux && x86_64'
      }
      steps {
        script {
          def (server, user, repo) = extractFromScmUrl()
          env.REPO_NAME = repo
        }
      }
    }
    stage('Build') {
      parallel {
        stage('🏗️ Build') {
          agent {
            label 'linux && x86_64'
          }
          stages {
            stage('Checkout') {
              steps {
                println "Stage running on ${env.NODE_NAME}"

                dir(REPO_NAME){
                  checkoutScmShallow()
                }
              }
            } // stage('Checkout')

            stage('Apps build') {
              steps {
                dir(REPO_NAME) {
                  withTools(params.PREV_TOOLS_VERSION) {
                    withEnv(["XMOS_CMAKE_PATH=${WORKSPACE}/xcommon_cmake"]) {
                      // Build one of the configs with old XTC tools (15.2.1) for a DFU test which tests if an older tools version factory executable
                      // can download an upgrade image built with the latest tools.
                      build_dfu_test_config()
                    }
                  }

                  dir("app_usb_aud_xk_316_mc") {
                    xcoreBuild(toolsVersion: params.TOOLS_VERSION, buildDir: "build_loopback", archiveBins: false, cmakeOpts: "-DPARTIAL_TESTED_CONFIGS=1 -DEXTRA_BUILD_FLAGS='-DI2S_LOOPBACK=1' -DENABLE_I2S_TIMING_CHECK=ON")
                    sh 'for folder in bin/?*; do if [[ ! $folder == *"old_tools"* ]] ; then mv "$folder" "${folder/%/_i2sloopback}"; fi ; done'
                    sh 'for config in bin/?*/*.xe; do if [[ ! $config == *"old_tools"* ]] ; then mv "$config" "${config/%.xe/_i2sloopback.xe}"; fi ; done'
                  }

                  xcoreBuild(toolsVersion: params.TOOLS_VERSION, cmakeOpts: "-DBUILD_TESTED_CONFIGS=1 -DTEST_SUPPORT_CONFIGS=1 -DENABLE_I2S_TIMING_CHECK=ON")
                  stash includes: 'app_usb_aud_xk_316_mc/bin/**/*.xe, app_usb_aud_xk_316_mc/bin/**/*.bin', name: 'xk_316_mc_bin', useDefaultExcludes: false
                  stash includes: 'app_usb_aud_xk_216_mc/bin/**/*.xe', name: 'xk_216_mc_bin', useDefaultExcludes: false
                  stash includes: 'app_usb_aud_xk_evk_xu316/bin/**/*.xe', name: 'xk_evk_xu316_bin', useDefaultExcludes: false
                  stash includes: 'app_usb_aud_template/bin/*.xe', name: 'app_template_bin', useDefaultExcludes: false
                }

                // Stash the host tool sources from the dependencies fetched above, so the test stages
                // build xmos_mixer and xmosdfu from the same lib_xua/lib_dfu versions as the firmware
                dir("${WORKSPACE}") {
                  stash includes: 'lib_xua/host_usb_mixer_control/**', name: 'xmos_mixer_src', useDefaultExcludes: false
                  stash includes: 'lib_dfu/host/xmosdfu/**', name: 'xmosdfu_src', useDefaultExcludes: false
                  // Record the source versions; written outside the sandbox so no stray files are added to it
                  script {
                    def versions = ['lib_xua', 'lib_dfu'].collect { lib ->
                      "${lib} ${sh(script: "git -C ${lib} rev-parse HEAD", returnStdout: true).trim()}"
                    }.join('\n')
                    echo "Host tool source versions:\n${versions}"
                    dir(pwd(tmp: true)) {
                      writeFile file: 'host_tool_versions.txt', text: versions + '\n'
                      archiveArtifacts artifacts: 'host_tool_versions.txt', fingerprint: true
                    }
                  }
                }
              }
            } // stage('Apps build')

            stage("Archive sandbox") {
              steps {
                archiveSandbox(REPO_NAME)
              }
            } // stage("Archive sandbox")
          } // stages
          post {
            cleanup {
              xcoreCleanSandbox()
            }
          }
        } // stage('🏗️ Build')

        stage('Docs and lib checks') {
          // Use XCommon CMake to fetch dependencies, but then build using legacy XCommon Makefiles
          agent {
            label 'linux && x86_64'
          }
          stages {
            stage('Checkout') {
              steps {
                println "Stage running on ${env.NODE_NAME}"

                dir(REPO_NAME){
                  checkoutScmShallow()
                }
              }
            } // stage('Checkout')
            
            stage('Repo checks') {
              steps {
                warnError("Repo checks failed")
                {
                  runRepoChecks("${WORKSPACE}/${REPO_NAME}")
                }
              }
            } // stage('Repo checks')

            stage('Doc build') {
              steps {
                dir(REPO_NAME) {
                  createVenv()
                  withTools(params.TOOLS_VERSION) {
                    // Fetch all dependencies using XCommon CMake
                    sh "cmake -G 'Unix Makefiles' -B build -DDEPS_CLONE_SHALLOW=TRUE"
                  }
                  buildDocs(xmosdocVenvPath: ".")
                } // dir(REPO_NAME)
              } // steps
            } // stage('Doc build')

            stage('Check test configs') {
              steps {
                dir("${REPO_NAME}/tests") {
                  withTools(params.TOOLS_VERSION) {
                    // Check that the list of configs (app_configs_autogen.yml) that the tests run on is up to date
                    createVenv(reqFile: "requirements.txt")
                    withVenv() {
                      sh "python tools/app_configs_autogen/collect_configs.py check"
                    }
                  }
                }
              }
            }

          } // stages
          post {
            cleanup {
              xcoreCleanSandbox()
            }
          } // post
        } // stage('Docs and lib checks')
      } // parallel
    }  // stage('Build')

    // Validation only: run the two Windows cases for hardware_test_tools #29.
    stage('Regression Test') {
      parallel {
        stage('MacOS Intel') {
          when {
            beforeAgent true
            expression { false }
          }
          agent {
            label 'usb_audio && macos && x86_64 && xcore200-mcab && xcore.ai-explorer'
          }
          steps {
            println "Stage running on ${env.NODE_NAME}"

            dir("sw_audio_analyzer") {
              copyArtifacts filter: '**/*.xe', fingerprintArtifacts: true, projectName: 'xmos-int/sw_audio_analyzer/master', selector: lastSuccessful()
              copyArtifacts filter: 'host_xscope_controller/bin_macos/xscope_controller', fingerprintArtifacts: true, projectName: 'xmos-int/sw_audio_analyzer/master', selector: lastSuccessful()
            }

            dir(REPO_NAME) {
              checkoutScmShallow()

              unstash 'xk_216_mc_bin'
              unstash 'xk_evk_xu316_bin'

              dir("tests") {
                createVenv(reqFile: "requirements.txt")
                build_xmos_mixer("${WORKSPACE}/${REPO_NAME}/tests/tools")

                withTools(params.TOOLS_VERSION) {
                  withEnv(["USBA_MAC_PRIV_WORKAROUND=1"]) {
                    withVenv() {
                      dir("${env.VIRTUAL_ENV}/src/hardware-test-tools") {
                        sh 'cmake -B build -G Ninja'
                        sh 'ninja -C build'

                        dir("xsig") {
                          copyArtifacts filter: 'bin-macos-x86/xsig', fingerprintArtifacts: true, projectName: 'xmos-int/xsig/master', flatten: true, selector: lastSuccessful()
                        }
                        build_xmosdfu("${env.VIRTUAL_ENV}/src/hardware-test-tools/xmosdfu")
                      } // dir("${env.VIRTUAL_ENV}/src/hardware-test-tools")

                      withXTAG(["usb_audio_mc_xs2_dut", "usb_audio_mc_xs2_harness", \
                                "usb_audio_xcai_exp_dut", "usb_audio_xcai_exp_harness"]) { xtagIds ->
                        sh "pytest -v --level ${params.TEST_LEVEL} --junitxml=pytest_result_mac_intel.xml \
                            -o xk_216_mc_dut=${xtagIds[0]} -o xk_216_mc_harness=${xtagIds[1]} \
                            -o xk_evk_xu316_dut=${xtagIds[2]} -o xk_evk_xu316_harness=${xtagIds[3]} --midi-send-delay 0.001"
                      }
                      archiveArtifacts artifacts: "${env.VIRTUAL_ENV}/src/hardware-test-tools/xsig/glitch.*.csv", fingerprint: true, allowEmptyArchive: true
                    }
                  }
                }
              }
            }
          }
          post {
            always {
              archiveArtifacts artifacts: "${REPO_NAME}/tests/*.log", fingerprint: true, allowEmptyArchive: true
              archiveArtifacts artifacts: "${REPO_NAME}/tests/pytest_result_mac_intel.xml", fingerprint: true, allowEmptyArchive: true
              junit "${REPO_NAME}/tests/pytest_result_mac_intel.xml"
            }
            cleanup {
              xcoreCleanSandbox()
            }
          }
        }  // MacOS Intel

        stage('MacOS ARM') {
          when {
            beforeAgent true
            expression { false }
          }
          agent {
            label 'usb_audio && macos && arm64 && xcore.ai-mcab'
          }
          steps {
            println "Stage running on ${env.NODE_NAME}"

            dir("sw_audio_analyzer") {
              copyArtifacts filter: '**/*.xe', fingerprintArtifacts: true, projectName: 'xmos-int/sw_audio_analyzer/master', selector: lastSuccessful()
              copyArtifacts filter: 'host_xscope_controller/bin_macos/xscope_controller', fingerprintArtifacts: true, projectName: 'xmos-int/sw_audio_analyzer/master', selector: lastSuccessful()
            }

            dir(REPO_NAME) {
              checkoutScmShallow()

              unstash 'xk_316_mc_bin'
              unstash 'app_template_bin'

              dir("tests") {
                createVenv(reqFile: "requirements.txt")
                build_xmos_mixer("${WORKSPACE}/${REPO_NAME}/tests/tools")

                withTools(params.TOOLS_VERSION) {
                  withEnv(["USBA_MAC_PRIV_WORKAROUND=1"]) {
                    withVenv() {
                      dir("${env.VIRTUAL_ENV}/src/hardware-test-tools") {
                        sh 'cmake -B build -G Ninja'
                        sh 'ninja -C build'

                        dir("xsig") {
                          copyArtifacts filter: 'bin-macos-arm/xsig', fingerprintArtifacts: true, projectName: 'xmos-int/xsig/master', flatten: true, selector: lastSuccessful()
                        }
                        build_xmosdfu("${env.VIRTUAL_ENV}/src/hardware-test-tools/xmosdfu")
                      } // dir("${env.VIRTUAL_ENV}/src/hardware-test-tools")

                      withXTAG(["usb_audio_mc_xcai_dut", "usb_audio_mc_xcai_harness"]) { xtagIds ->
                        sh "pytest -v --level ${params.TEST_LEVEL} --junitxml=pytest_result_mac_arm.xml \
                            -o xk_316_mc_dut=${xtagIds[0]} -o xk_316_mc_harness=${xtagIds[1]} \
                            -o template_dut=${xtagIds[0]} -o template_harness=${xtagIds[1]}"
                      }
                      archiveArtifacts artifacts: "${env.VIRTUAL_ENV}/src/hardware-test-tools/xsig/glitch.*.csv", fingerprint: true, allowEmptyArchive: true
                    }
                  }
                }
              }
            }
          }
          post {
            always {
              archiveArtifacts artifacts: "${REPO_NAME}/tests/*.log", fingerprint: true, allowEmptyArchive: true
              archiveArtifacts artifacts: "${REPO_NAME}/tests/pytest_result_mac_arm.xml", fingerprint: true, allowEmptyArchive: true
              junit "${REPO_NAME}/tests/pytest_result_mac_arm.xml"
            }
            cleanup {
              xcoreCleanSandbox()
            }
          }
        }  // MacOS ARM

        stage('Windows 10') {
          agent {
            label 'usb_audio && windows10 && xcore.ai-mcab'
          }
          steps {
            println "Stage running on ${env.NODE_NAME}"

            dir ("C:/Users/xmos/.xtag") {
              script {
                if (fileExists('acquired')) {
                  sh 'rm acquired'
                }
              }
            }

            dir("sw_audio_analyzer") {
              copyArtifacts filter: '**/*.xe', fingerprintArtifacts: true, projectName: 'xmos-int/sw_audio_analyzer/master', selector: lastSuccessful()
              copyArtifacts filter: 'host_xscope_controller/bin_windows/xscope_controller.exe', fingerprintArtifacts: true, projectName: 'xmos-int/sw_audio_analyzer/master', selector: lastSuccessful()
            }

            dir(REPO_NAME) {
              checkoutScmShallow()

              unstash 'xk_316_mc_bin'
              unstash 'app_template_bin'

              dir("tests") {
                createVenv(reqFile: "requirements.txt")
                build_xmos_mixer("${WORKSPACE}/${REPO_NAME}/tests/tools")

                withTools(params.TOOLS_VERSION) {
                  withVenv() {
                    dir("${env.VIRTUAL_ENV}/src/hardware-test-tools") {
                      withVS() {
                        sh "cmake -B build -G Ninja"
                        sh "ninja -C build"
                      }

                      dir("xsig") {
                        copyArtifacts filter: 'bin-windows-x86/xsig.exe', fingerprintArtifacts: true, projectName: 'xmos-int/xsig/master', flatten: true, selector: lastSuccessful()
                      }
                    } // dir("${env.VIRTUAL_ENV}/src/hardware-test-tools")
                    withXTAG(["usb_audio_mc_xcai_dut"]) { xtagIds ->
                      sh "pytest -v --level nightly --junitxml=pytest_result_windows10.xml \
                          -o xk_316_mc_dut=${xtagIds[0]} \
                          'test_midi.py::test_midi_loopback[xk_316_mc-2AMi8o8mxxxxx]'"
                    }
                    archiveArtifacts artifacts: "${env.VIRTUAL_ENV}/src/hardware-test-tools/xsig/glitch.*.csv", fingerprint: true, allowEmptyArchive: true
                  }
                }
              }
            }
          }
          post {
            always {
              archiveArtifacts artifacts: "${REPO_NAME}/tests/*.log", fingerprint: true, allowEmptyArchive: true
              archiveArtifacts artifacts: "${REPO_NAME}/tests/pytest_result_windows10.xml", fingerprint: true, allowEmptyArchive: true
              junit "${REPO_NAME}/tests/pytest_result_windows10.xml"
            }
            cleanup {
              xcoreCleanSandbox()
            }
          }
        }  // Windows 10

        stage('Windows 11') {
          agent {
            label 'usb_audio && windows11 && xcore.ai-mcab'
          }
          steps {
            println "Stage running on ${env.NODE_NAME}"

            dir("C:/Users/xmos/.xtag") {
              script {
                if (fileExists('acquired')) {
                  sh 'rm acquired'
                }
              }
            }

            dir("sw_audio_analyzer") {
              copyArtifacts filter: '**/*.xe', fingerprintArtifacts: true, projectName: 'xmos-int/sw_audio_analyzer/master', selector: lastSuccessful()
              copyArtifacts filter: 'host_xscope_controller/bin_windows/xscope_controller.exe', fingerprintArtifacts: true, projectName: 'xmos-int/sw_audio_analyzer/master', selector: lastSuccessful()
            }

            dir(REPO_NAME) {
              checkoutScmShallow()

              unstash 'xk_316_mc_bin'
              unstash 'app_template_bin'

              dir("tests") {
                createVenv(reqFile: "requirements.txt")
                build_xmos_mixer("${WORKSPACE}/${REPO_NAME}/tests/tools")

                withTools(params.TOOLS_VERSION) {
                  withVenv() {
                    dir("${env.VIRTUAL_ENV}/src/hardware-test-tools") {
                      withVS() {
                        sh "cmake -B build -G Ninja"
                        sh "ninja -C build"
                      }

                      dir("xsig") {
                        copyArtifacts filter: 'bin-windows-x86/xsig.exe', fingerprintArtifacts: true, projectName: 'xmos-int/xsig/master', flatten: true, selector: lastSuccessful()
                      }
                    } // dir("${env.VIRTUAL_ENV}/src/hardware-test-tools")
                    withXTAG(["usb_audio_mc_xcai_dut", "usb_audio_mc_xcai_harness"]) { xtagIds ->
                      sh "pytest -v --level smoke --junitxml=pytest_result_windows11.xml \
                          -o xk_316_mc_dut=${xtagIds[0]} -o xk_316_mc_harness=${xtagIds[1]} \
                          'test_adat.py::test_adat_output[xk_316_mc-2AMi20o20xxxaax_hibw]'"
                    }
                    archiveArtifacts artifacts: "${env.VIRTUAL_ENV}/src/hardware-test-tools/xsig/glitch.*.csv", fingerprint: true, allowEmptyArchive: true
                  }
                }
              }
            }
          }
          post {
            always {
              archiveArtifacts artifacts: "${REPO_NAME}/tests/*.log", fingerprint: true, allowEmptyArchive: true
              archiveArtifacts artifacts: "${REPO_NAME}/tests/pytest_result_windows11.xml", fingerprint: true, allowEmptyArchive: true
              junit "${REPO_NAME}/tests/pytest_result_windows11.xml"
            }
            cleanup {
              xcoreCleanSandbox()
            }
          }
        }  // Windows 11
      }
    }  // Regression Test

    stage('🚀 Release') {
      when {
        expression { triggerRelease.isReleasable() }
      }
      steps {
        triggerRelease()
      }
    } // stage('🚀 Release')
  } // stages
} // pipeline
