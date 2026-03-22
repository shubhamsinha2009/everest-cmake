// SPDX-License-Identifier: Apache-2.0
// Copyright Pionix GmbH and Contributors to EVerest

#include "interface_minievseImpl.hpp"

namespace module {
namespace main {

void interface_minievseImpl::init() {
}

void interface_minievseImpl::ready() {
}

std::string interface_minievseImpl::handle_get_status() {
    // your code for cmd get_status goes here
    return "everest";
}

} // namespace main
} // namespace module
